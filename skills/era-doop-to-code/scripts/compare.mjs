#!/usr/bin/env node
// Screenshot a running page and pixel-diff it against a Doop frame export.
// Uses the Playwright installed in the current project (run from the frontend repo).
// Output: actual.png, diff.png in --out, and a JSON summary on stdout.
//
// --ref    the frame exported as PNG at --scale (default 2); --width/--height are the frame's size.
// --full-page  for a frame taller than the screen; keep --height at the real viewport height.
// --setup  a module whose default export is async (page, context) => {}, called before the page
//          loads. Use it for mocks, sign-in and theme, e.g. page.emulateMedia({ colorScheme: 'dark' }).
//          To reach a state behind a click, register the click there and wait for the result:
//            page.once('load', () => page.click('text=New order'))   with   --wait '[role=dialog]'
// --styles "sel1,sel2"  also prints the computed styles and boxes of those elements.
// Animations and transitions are switched off, so motion needs its own check.

import { createRequire } from 'node:module'
import { mkdirSync, readFileSync, writeFileSync, existsSync } from 'node:fs'
import { resolve, join } from 'node:path'
import { pathToFileURL } from 'node:url'

function parseArgs(argv) {
  const args = { scale: 2, threshold: 24, out: 'doop-compare', grid: 16 }
  for (let i = 0; i < argv.length; i++) {
    const key = argv[i].replace(/^--/, '')
    const next = argv[i + 1]
    if (key === 'full-page') {
      args.fullPage = true
      continue
    }
    args[key] = next
    i++
  }
  for (const k of ['width', 'height', 'scale', 'threshold', 'grid']) {
    if (args[k] !== undefined) args[k] = Number(args[k])
  }
  return args
}

function loadPlaywright() {
  const require = createRequire(join(process.cwd(), 'noop.js'))
  for (const name of ['playwright', '@playwright/test', 'playwright-core']) {
    try {
      return require(name)
    } catch {}
  }
  console.error('Playwright not found from', process.cwd(), '- run this from the frontend repo.')
  process.exit(2)
}

async function loadReference(ref) {
  if (/^https?:\/\//.test(ref)) {
    const res = await fetch(ref)
    if (!res.ok) throw new Error(`Could not download reference: ${res.status}`)
    return Buffer.from(await res.arrayBuffer())
  }
  return readFileSync(resolve(ref))
}

const args = parseArgs(process.argv.slice(2))
if (!args.url || !args.ref || !args.width || !args.height) {
  console.error(
    'Usage: compare.mjs --url <page> --ref <png path|url> --width <px> --height <px> ' +
      '[--scale 2] [--out dir] [--setup module.mjs] [--wait selector] [--full-page] ' +
      '[--styles "sel1,sel2"] [--threshold 24] [--grid 16]',
  )
  process.exit(2)
}

const { chromium } = loadPlaywright()
const outDir = resolve(args.out)
mkdirSync(outDir, { recursive: true })
const refBuffer = await loadReference(args.ref)
writeFileSync(join(outDir, 'reference.png'), refBuffer)

const browser = await chromium.launch()
try {
  const context = await browser.newContext({
    viewport: { width: args.width, height: args.height },
    deviceScaleFactor: args.scale,
    reducedMotion: 'reduce',
  })
  const page = await context.newPage()

  if (args.setup) {
    const setupPath = resolve(args.setup)
    if (!existsSync(setupPath)) throw new Error(`Setup module not found: ${setupPath}`)
    const setup = (await import(pathToFileURL(setupPath).href)).default
    await setup(page, context)
  }

  await page.goto(args.url, { waitUntil: 'networkidle' })
  if (args.wait) await page.waitForSelector(args.wait)
  await page.evaluate(() => document.fonts.ready)
  await page.addStyleTag({
    content: '*,*::before,*::after{transition:none!important;animation:none!important;caret-color:transparent!important}',
  })

  const actualBuffer = await page.screenshot({ fullPage: Boolean(args.fullPage) })
  writeFileSync(join(outDir, 'actual.png'), actualBuffer)

  let styles
  if (args.styles) {
    const selectors = args.styles.split(',').map((s) => s.trim()).filter(Boolean)
    styles = await page.evaluate((sels) => {
      const props = [
        'font-family', 'font-size', 'font-weight', 'line-height', 'letter-spacing', 'color',
        'background-color', 'padding', 'margin', 'gap', 'border', 'border-radius', 'box-shadow',
        'width', 'height',
      ]
      return sels.map((sel) => {
        const nodes = [...document.querySelectorAll(sel)].slice(0, 5)
        return {
          selector: sel,
          matches: nodes.map((el) => {
            const cs = getComputedStyle(el)
            const r = el.getBoundingClientRect()
            return {
              text: (el.textContent || '').trim().slice(0, 60),
              box: { x: Math.round(r.x), y: Math.round(r.y), w: Math.round(r.width), h: Math.round(r.height) },
              style: Object.fromEntries(props.map((p) => [p, cs.getPropertyValue(p)])),
            }
          }),
        }
      })
    }, selectors)
  }

  const diffPage = await context.newPage()
  await diffPage.setContent('<html><body></body></html>')
  const result = await diffPage.evaluate(
    async ({ refB64, actB64, threshold, grid, scale }) => {
      const load = (b64) =>
        new Promise((ok, fail) => {
          const img = new Image()
          img.onload = () => ok(img)
          img.onerror = fail
          img.src = `data:image/png;base64,${b64}`
        })
      const [ref, act] = await Promise.all([load(refB64), load(actB64)])
      const w = Math.max(ref.width, act.width)
      const h = Math.max(ref.height, act.height)
      const pixels = (img) => {
        const c = new OffscreenCanvas(w, h)
        const ctx = c.getContext('2d')
        ctx.fillStyle = '#ff00ff'
        ctx.fillRect(0, 0, w, h)
        ctx.drawImage(img, 0, 0)
        return ctx.getImageData(0, 0, w, h).data
      }
      const a = pixels(ref)
      const b = pixels(act)
      const out = new OffscreenCanvas(w, h)
      const octx = out.getContext('2d')
      const diff = octx.createImageData(w, h)
      const cell = grid * scale
      const cols = Math.ceil(w / cell)
      const rows = Math.ceil(h / cell)
      const cellCounts = new Array(cols * rows).fill(0)
      let mismatched = 0
      for (let y = 0; y < h; y++) {
        for (let x = 0; x < w; x++) {
          const i = (y * w + x) * 4
          const d = Math.max(Math.abs(a[i] - b[i]), Math.abs(a[i + 1] - b[i + 1]), Math.abs(a[i + 2] - b[i + 2]))
          if (d > threshold) {
            mismatched++
            cellCounts[Math.floor(y / cell) * cols + Math.floor(x / cell)]++
            diff.data.set([255, 0, 0, 255], i)
          } else {
            const g = 255 - (255 - (a[i] * 0.3 + a[i + 1] * 0.59 + a[i + 2] * 0.11)) * 0.25
            diff.data.set([g, g, g, 255], i)
          }
        }
      }
      octx.putImageData(diff, 0, 0)
      const blob = await out.convertToBlob({ type: 'image/png' })
      const buf = new Uint8Array(await blob.arrayBuffer())
      let bin = ''
      for (let i = 0; i < buf.length; i += 0x8000) bin += String.fromCharCode(...buf.subarray(i, i + 0x8000))

      const cellArea = cell * cell
      const hot = cellCounts
        .map((count, idx) => ({ count, col: idx % cols, row: Math.floor(idx / cols) }))
        .filter((c) => c.count / cellArea > 0.02)
      const seen = new Set()
      const regions = []
      for (const start of hot) {
        const key = `${start.col},${start.row}`
        if (seen.has(key)) continue
        const hotSet = new Set(hot.map((c) => `${c.col},${c.row}`))
        const stack = [start]
        seen.add(key)
        let minC = start.col, maxC = start.col, minR = start.row, maxR = start.row, total = 0
        while (stack.length) {
          const c = stack.pop()
          total += cellCounts[c.row * cols + c.col]
          minC = Math.min(minC, c.col); maxC = Math.max(maxC, c.col)
          minR = Math.min(minR, c.row); maxR = Math.max(maxR, c.row)
          for (const [dc, dr] of [[1, 0], [-1, 0], [0, 1], [0, -1]]) {
            const k = `${c.col + dc},${c.row + dr}`
            if (hotSet.has(k) && !seen.has(k)) {
              seen.add(k)
              stack.push({ col: c.col + dc, row: c.row + dr })
            }
          }
        }
        regions.push({
          x: minC * grid, y: minR * grid,
          w: (maxC - minC + 1) * grid, h: (maxR - minR + 1) * grid,
          mismatchedPixels: total,
        })
      }
      regions.sort((p, q) => q.mismatchedPixels - p.mismatchedPixels)

      return {
        referenceSize: { w: ref.width, h: ref.height },
        actualSize: { w: act.width, h: act.height },
        sizeMismatch: ref.width !== act.width || ref.height !== act.height,
        mismatchPercent: Number(((mismatched / (w * h)) * 100).toFixed(3)),
        regions: regions.slice(0, 12),
        diffB64: btoa(bin),
      }
    },
    {
      refB64: refBuffer.toString('base64'),
      actB64: actualBuffer.toString('base64'),
      threshold: args.threshold,
      grid: args.grid,
      scale: args.scale,
    },
  )

  writeFileSync(join(outDir, 'diff.png'), Buffer.from(result.diffB64, 'base64'))
  delete result.diffB64
  const summary = {
    ...result,
    regionUnits: 'design px (divide image px by --scale)',
    files: {
      reference: join(outDir, 'reference.png'),
      actual: join(outDir, 'actual.png'),
      diff: join(outDir, 'diff.png'),
    },
    ...(styles ? { styles } : {}),
  }
  writeFileSync(join(outDir, 'summary.json'), JSON.stringify(summary, null, 2))
  console.log(JSON.stringify(summary, null, 2))
} finally {
  await browser.close()
}

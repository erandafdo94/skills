# React defaults

Recommended defaults, each with its reason. Verify versions before proposing (step 2).

## Project

- **Vite + React + TypeScript** (`npm create vite@latest`, react-ts template). If the app needs SSR or SEO, propose Next.js instead and say why.
- **TypeScript strict**: `strict`, `noUncheckedIndexedAccess`, `noImplicitOverride` set to `true`.
- **Package manager**: keep the one the repo already uses; pnpm for a new repo.

## Layout

```
src/
  app/            # providers, router, app shell
  features/<name>/{api,components,hooks}/
  components/ui/  # shared primitives
  lib/            # framework-free helpers
tests/e2e/
```

## Lint and format

- **ESLint** flat config with `typescript-eslint` (type-checked rules), `eslint-plugin-react-hooks` and `eslint-plugin-jsx-a11y`.
- **Prettier** for formatting, with `eslint-config-prettier` so the two do not fight.

## Tests

| Need | Recommended | Alternative | Why |
|---|---|---|---|
| Unit and component | Vitest | Jest | Shares Vite's config and transforms; fast |
| DOM testing | React Testing Library + `@testing-library/user-event` | | Tests what the user sees, not implementation details |
| API mocking | MSW | | Mocks at the network level, so components use their real fetch code |
| End-to-end | Playwright | Cypress | Multi-browser, parallel, reliable auto-waiting |
| Accessibility | `@axe-core/playwright` | | Catches a11y regressions in e2e runs |

## Data and state

- TanStack Query for server state.
- React Hook Form + Zod for forms.
- Generate the API client from the backend's OpenAPI document (orval or openapi-typescript), so frontend types cannot drift from the API.

---
name: era-debug
description: Find and fix the root cause of a bug or performance regression, with a test that proves it stays fixed.
disable-model-invocation: true
argument-hint: "The symptom: error, wrong output, or slowness"
---

Fix the **root cause**, not the symptom. Evidence decides every step: nothing gets fixed until a test or a measurement goes **red** on the bug.

## 1. Pin the symptom

Collect the facts before touching code: the exact error and stack trace, where it happens (endpoint, job, page), since when, how often, and for whom. Check what changed: `git log` since the last known-good version, recent deploys, config changes, dependency bumps. If a logs or traces tool is connected (Grafana, Application Insights, Railway), query it for the failing requests.

Done when you can state the symptom in one line with a frequency ("POST /orders returns 500 for ~2% of requests since Tuesday's deploy").

## 2. Reproduce

Check the branch before changing code. When HEAD is a branch named in `## Branches` in `CONVENTIONS.md` (or `main`, `master`, `dev` or `develop` when that section is missing), propose a branch name and its base, ask, and create it. Why: work built on `dev` lands on `dev`, and `/era-review` then finds nothing to review. Use `fix/<slug>` from the feature base, or `hotfix/<slug>` from the production branch when the bug is in production and cannot wait for the next release.

Write the smallest reproduction that fails: a test at a public seam (preferred), or a script. Run it and see it fail for the bug's reason.

- **Intermittent bugs**: run the reproduction in a loop and record the failure rate.
- **Performance**: measure first and set a target number. Use BenchmarkDotNet, `dotnet-counters`, `dotnet-trace`, EF Core query logging, the React Profiler, or the stack's equivalent profiler.

Done when HEAD is a work branch, and the reproduction is red reliably or the failure rate is known. If you cannot reproduce it, add instrumentation (logs, metrics, a trace span) at the suspected path, and tell the user what to capture.

## 3. Hypothesise

List up to 3 hypotheses, ranked by likelihood. For each, give the evidence that would confirm or kill it, and test the cheapest one first. Check [suspects.md](suspects.md) for the bug classes that match the symptom.

Done when one hypothesis is confirmed by evidence (a log line, a debugger value, a changed test result), not by reasoning alone.

## 4. Fix

Make the smallest change that removes the root cause. Then search the codebase for the same pattern elsewhere (`grep` the shape of the bug) and list every other site.

Done when the change is made and every other site is listed.

## 5. Lock it

The reproduction becomes a regression test, named for the bug's behaviour. Run `era-unslop` on your changes with the Skill tool. Done when:

- The regression test passes.
- The full suite passes.
- For performance, the measurement meets the target.

## 6. Report

- **Root cause**: one line.
- **Fix**: one line, with `file:line`.
- **Why it happened**: the gap that let it in (a missing test, an unclear convention, a library default).
- **Same pattern elsewhere**: the sites from step 4, and whether you fixed them.

When the cause is systemic, propose one rule for `CONVENTIONS.md` that would prevent it.

Leave the work uncommitted, and end with: "Check it with `/era-review`."

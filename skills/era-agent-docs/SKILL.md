---
name: era-agent-docs
description: "Write or tighten a document an agent reads: a skill, CLAUDE.md or AGENTS.md, or a doc they point to. Use when creating or editing a skill, or changing CLAUDE.md or AGENTS.md."
---

Write the document so the agent follows the **same path every run**. The output may differ; the process must not.

## 1. Pick the shape

- **Steps** are what the agent does, in order. **Reference** is rules and facts it looks up.
- **Branches** are the different cases the document handles. Inline what every branch needs; move what only some branches need into a sibling file behind a pointer.
- **Skill only:** choose invocation.
  - **Model-invoked** (has a `description`) when the agent or another skill must reach it alone. The description is loaded every turn, so it pays rent.
  - **User-invoked** (`disable-model-invocation: true`) when only you type it. The description becomes a one-line human summary.
- In this repo, start from `templates/SKILL.md` and keep the folder and `name:` in sync.

Done when every piece of content is labelled step, inline reference or disclosed reference.

## 2. Write the pointers

A **pointer** is any always-loaded line that names material elsewhere: a skill `description`, a `CLAUDE.md` line linking a doc. Its wording decides when the agent reaches the material.

- **Lead with the trigger word** you actually type in prompts.
- **One trigger per branch.** Collapse synonyms of the same case.
- **What it is, then when.** Cut anything the body already says.

Done when each pointer names the material and every distinct trigger, and nothing else.

## 3. Write the steps

- **End every step on a done check** the agent can verify: "every changed endpoint has a test", not "tests are understood".
- **Make the check demanding** when you want legwork: "every", "each", "all" beat "a list of".
- **If the agent rushes a step** despite a sharp check, split the later steps into another skill or a subagent. Splitting inside the same context does not hide them.

Done when every step ends on a checkable, exhaustive done line.

## 4. Write the reference

- **Group by concept.** Keep a concept's rule, reason and gotcha under one heading.
- **Use pretrained words** that carry a behaviour in one token (_tight_ loop, _red_ test, _slop_). Repeat the word, never the definition.
- **State the target.** Write "one-line comments", not "no long comments". Keep a prohibition only as a hard guardrail, and pair it with what to do.

## 5. Prune

Apply every rule to every line.

1. **No-op**: the model does it anyway. Delete the whole sentence.
2. **Duplicate**: the same meaning lives elsewhere. Keep one source.
3. **Cache**: it restates a config file, script or `--help`. Delete it unless the lookup is expensive. Keep reasons, conventions and gotchas the files do not show.
4. **Stale**: it no longer matches the code or the behaviour. Delete or fix.
5. **Weak word**: "be thorough" changes nothing. Use a stronger word or a concrete check.
6. **Sprawl**: the file is long even though every line is live. Disclose reference or split by branch.

Done when every line has passed all six rules.

## Report

The file(s) changed, then one line per prune rule that fired, with its count (`1. No-op: 4`).

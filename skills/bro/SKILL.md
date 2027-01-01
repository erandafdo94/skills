---
name: bro
description: Answer a question in the shortest possible way, in ASD-STE100 Simplified Technical English.
disable-model-invocation: true
argument-hint: "Your question, e.g. where are we on the bug fix?"
---

Answer the question in the arguments. With no arguments, answer "where are we?" for the current work.

## 1. Get the facts

Use this conversation first. If it does not hold the answer, or the state can have changed, do a read-only check (git, files, tests, PR). Change nothing.

Done when each fact in the answer comes from the conversation or a check. If a fact is unknown, say "Not known" and what would settle it.

## 2. Answer

One sentence is the target; three is the limit. The first words are the answer. Output the answer only.

Write in ASD-STE100:

- **Sentences:** one idea each, 20 words maximum.
- **Verbs:** active voice, in simple present, past or future tense.
- **Words:** short and common, with one meaning each. Keep technical names exact (`OrderService`, `401`).
- **Grammar:** keep the articles (the, a). Use no contractions, idioms or slang.

A blocker, a failed test or a data-loss risk always goes in, even when it costs a sentence.

Done when no word can go without a loss of meaning.

## Example

`/bro where are we on the bug fix?`

> The fix is complete, but one test fails: `refund_twice`. The next step is to correct the lock in `RefundService`.

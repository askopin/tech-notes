---
title: "What Is Spec-Driven Development? A Practical Overview"
subtitle: "Spec → plan → tasks → implement, the three levels of spec adoption, current tooling, and where the approach falls short"
audience: internal, technical
status: outline
target_words: 1250
prompt: >
  Spec as the main artifact: spec → plan → tasks → implement.
  Levels spec-first/spec-anchored/spec-as-source, SDD tools,
  approach criticism (pros/cons).
---

# Outline: Spec-Driven Development (intro)

| # | Section | Words | What it covers |
|---|---------|------:|----------------|
| 0 | Title + subtitle | ~20 | The title says plainly what the article is about. |
| 1 | Problem and definition | 180 | What goes wrong when AI-assisted coding has no written spec: intent gets lost in chat history, there is nothing to check the output against, and changing requirements cause rework. Then what SDD is: the spec is the main artifact and the code follows from it. |
| 2 | Workflow: spec → plan → tasks → implement | 280 | The four steps, what each one produces, and where a person reviews the result. Illustrated with one small example spec and the plan and tasks that come from it. |
| 3 | Three levels of SDD | 200 | Spec-first, spec-anchored and spec-as-source: how they differ in what happens to the spec after the code is written. Summarised in a table. |
| 4 | Tool landscape | 130 | A short overview of existing SDD tools, grouped by how they approach the workflow. |
| 5 | Pros | 130 | What SDD gives you: intent is kept, results are more predictable, mistakes are caught earlier in review, and agents get better context. |
| 6 | Cons / criticism | 170 | Where SDD falls short: it can turn into waterfall, specs drift from the code, long specs are tiring to review, LLM output is not deterministic, a detailed spec gives a false sense of control, and it is overkill for small tasks. |
| 7 | When to use / not | 70 | When SDD is worth it and when it isn't, e.g. a change across several modules versus a one-file fix. |
| 8 | Conclusion | 80 | A short summary and a suggested next step for the reader. |
|   | **Total** | **~1,260** | |

## Notes
- Sections 2 and 3 are the core (~40% of words).
- Visuals: one workflow diagram (2), one table (3).
- Pros and cons about equal length.

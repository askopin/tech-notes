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
| 2 | The spec | 280 | The spec as the core artifact of SDD, and the properties of a good spec: intent, unambiguity, testability, completeness within scope, explicit unknowns, structure, no redundancy, traceability, long life. |
| 3 | Workflow: spec → plan → tasks → implement → validate | 320 | The five steps, what each one produces, and where a person reviews the result. Illustrated with one small example spec and the plan and tasks that come from it. |
| 4 | Three levels of SDD | 230 | Spec-first, spec-anchored and spec-as-source: how they differ in what happens to the spec after the code is written. Summarised in a table. |
| 5 | Tool landscape | 130 | A short overview of existing SDD tools, grouped by how they approach the workflow. |
| 6 | Pros | 130 | What SDD gives you: intent is kept, results are more predictable, mistakes are caught earlier in review, and agents get better context. |
| 7 | Cons / criticism | 170 | Where SDD falls short: it can turn into waterfall, specs drift from the code, long specs are tiring to review, LLM output is not deterministic, a detailed spec gives a false sense of control, and it is overkill for small tasks. |
| 8 | When to use / not | 70 | When SDD is worth it and when it isn't, e.g. a change across several modules versus a one-file fix. |
| 9 | Conclusion | 80 | A short summary and a suggested next step for the reader. |
|   | **Total** | **~1,630** | Over the 1,250 target; budgets need rebalancing. |

## Notes
- Sections 2–4 are the core.
- Visuals: one workflow diagram (3), one table (4).
- Pros and cons about equal length.

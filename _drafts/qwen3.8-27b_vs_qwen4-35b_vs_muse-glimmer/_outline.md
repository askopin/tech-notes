---
title: "Local Models for Coding and Chat: Qwen3.8 27B, Qwen4 35B-A3B and Muse Glimmer"
target_words: 2500
prompt: >
  Three local models on Apple Silicon (Qwen3.8 27B, Qwen4 35B-A3B, Muse Glimmer)
  given the same coding task through an agent harness, with Claude Code + Haiku 5.5
  as a reference. Per run: the process (time and result of each step), the verdict,
  and a review of the produced code and workflow. Then one creative chat prompt
  answered by each model, with a consistency grade per answer.
---

# Outline

Word budgets exclude the collapsed model answers in section 4.

| # | Section | Words | Purpose |
|---|---------|------:|---------|
| 0 | Title | ~10 | |
| 1 | Intro | 60 | What was compared and how. |
| 2 | Setup | 200 | Hardware, inference server, models, sampling settings, agents; the Glimmer disclaimer. |
| 3 | Coding benchmark | 1,600 | Prompt, notes, grading method, one subsection per run (process table, verdict, code review), summary table. |
| 4 | Chat "benchmark" | 650 | Prompt, then per model: collapsed answer, author's verdict, consistency grade. |
|   | **Total** | **~2,500** | |

## Notes
- Source: `~/Projects/benchmarks/invasion_game.md` (author's observations) and the five project folders next to it.
- Grades are 1–5. Code: architecture, tests, correctness. Workflow: task list, commits.
- No conclusion section.

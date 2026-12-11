---
title: "AI Coding Workflow: Working with an Existing Project"
target_words: 1800
prompt: >
  How the agent explores the repository, finds code and assesses the impact
  of changes. Legacy, tasks spanning several files, the Plan → Code → Review
  loop, Git and diff. Expected length 1200–2000 words.
---

# Outline: AI coding workflow in an existing project

| # | Section | Words | What it covers |
|---|---------|------:|----------------|
| 0 | Title | ~10 | The title says plainly what the article is about. |
| 1 | Problem: existing code vs a new project | 150 | Why working in an existing codebase is different from generating a new project: the agent starts without knowledge of the code, conventions and history, and a change has to fit what is already there. What the rest of the article covers. |
| 2 | How the agent learns the repository | 240 | What the agent reads first and why: README and docs, project instruction files for agents, directory layout, build and test configuration, dependency manifests. Learning conventions from existing code. The context limit: the agent can't read everything, so exploration has to be targeted. |
| 3 | Finding the relevant code | 200 | Text search, symbol and reference search, following the call chain from an entry point (route, CLI command, UI handler), using tests as examples of how the code is used. What the person can give to speed this up: file names, an error message, a stack trace. |
| 4 | Assessing the impact of a change | 200 | What a change can affect beyond the edited lines: callers, shared modules, public API, configuration, data and migrations, tests. How the agent finds them and what it should report before editing. |
| 5 | Legacy code | 200 | What makes legacy harder: few or no tests, implicit conventions, dead code, outdated docs. Practices: tests that record current behaviour before changing it, small steps, keeping the existing style instead of rewriting. |
| 6 | Tasks across several files | 200 | Splitting a change into steps, the order of edits (contracts and types first, then callers), keeping files consistent with each other, building and running tests after each step. |
| 7 | The Plan → Code → Review loop | 280 | What each step produces and where the person checks it: the plan (files to change, approach, risks) is the cheapest place to catch a wrong direction; code is written against the approved plan; review compares the result with the plan. When to go back to the plan instead of patching the code. Illustrated with one small example task. |
| 8 | Git and diffs | 220 | A branch per task, small commits as checkpoints and rollback points, the diff as the main review surface, `git log` and `git blame` as a source of context about why the code is the way it is. |
| 9 | Conclusion | 90 | A short summary and a suggested next step for the reader. |
|   | **Total** | **~1,790** | Within the 1,200–2,000 range. |

## Notes
- Sections 2–4 (exploration) and 7 (the loop) are the core.
- Visuals: one diagram of the Plan → Code → Review loop (7); optionally a checklist for impact assessment (4).
- Section 7 can link to the SDD article (`sdd-intro`), where spec → plan → tasks → implement is described; keep the overlap small.
- Sections 5 and 6 can be merged if the total runs long.

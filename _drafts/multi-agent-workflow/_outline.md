---
title: "Multi-Agent Workflows: Roles, Models, Worktrees and Builds"
target_words: 2500
prompt: >
  Running several coding agents on one project. What switching between agents
  costs, and why parallel work pays off anyway (prototypes, waiting for people,
  keeping a task's state between switches); separate agents with different
  models for discovery, implementation and review, and why and when a clean
  context matters; one git worktree per agent, with flow as an example of the
  idea (not shared: tied to the author's tools); isolating builds and removing
  build artifacts together with the worktree (Xcode DerivedData); queueing
  builds with tools such as xq.
---

# Outline

| # | Section | Words | What it covers |
|---|---------|------:|----------------|
| 0 | Title | ~10 | |
| 1 | Intro | 160 | One agent vs several; the two kinds of problems; flow as an example of the idea, not a published tool. |
| 2 | The cost of switching between agents | 340 | Token multiplier (Anthropic numbers), cold start, no shared cache, lossy handoffs, coordinator context, latency. When a split is worth it. Diagram: subagent context. |
| 3 | Why run tasks in parallel anyway | 350 | Parallel prototypes, waiting for design/product/external dependencies/approvals, keeping a task's state in its worktree when switching away and back; the person as the limit. Diagram: timeline. |
| 4 | Discovery, implementation and review with different models | 520 | What each role needs and which model fits; handoff through files; why the reviewer gets a clean context; when it doesn't help; flow's model table. Diagram: roles. |
| 5 | One worktree per agent | 450 | Worktree + branch per unit of work, flow's layout, slots and dependencies, squashed landing, cleanup checks, conflicts and tracks. Diagram: worktrees. |
| 6 | Build isolation and cleanup | 400 | Shared state outside the repo (ports, databases); per-worktree values in `.env`; DerivedData keyed by path and left behind; `-derivedDataPath`; package caches. Diagram: DerivedData. |
| 7 | Queueing builds | 280 | Competition for CPU, memory and simulators; xq. Diagram: build queue. |
|   | **Total** | **~2,500** | |

## Notes
- Sample project: `~/Projects/agentic_flow` (README, `docs/design.md`). Don't link it.
- Diagrams are hand-written SVGs in `assets/multi-agent-workflow/`.
- No conclusion section.

## Reading list
1. How we built our multi-agent research system. Anthropic, Jun 2025. https://www.anthropic.com/engineering/multi-agent-research-system — agents ~4× chat tokens, multi-agent ~15×; worth it only for high-value, parallelizable tasks. [2]
2. Don't Build Multi-Agents. Cognition, Jun 2025. https://cognition.com/blog/dont-build-multi-agents — parallel writers make conflicting decisions. [2]
3. Multi-Agents: What's Actually Working. Cognition, Apr 2026. https://cognition.com/blog/multi-agents-working — read-only subagents work, writes stay single-threaded. [2, 4]
4. Claude Code docs: subagents. https://code.claude.com/docs/en/sub-agents [4]
5. Run parallel sessions with worktrees. Anthropic docs. https://code.claude.com/docs/en/worktrees [5]
6. xq. https://github.com/freddi-kit/xq — build queue and simulator lender for one Mac. [7]

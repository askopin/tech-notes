---
title: "Multi-Agent Workflows: Roles, Models, Worktrees and Builds"
target_words: 2500
prompt: >
  Running several coding agents on one project. What switching between agents
  costs, and why parallel work pays off anyway (prototypes, waiting for people,
  keeping a task's state between switches); separate agents with different
  models for discovery, implementation and review, and why and when a clean
  context matters; one git worktree per agent, with the author's setup as an example of the
  idea (not shared: tied to the author's tools); isolating builds and removing
  build artifacts together with the worktree (Xcode DerivedData); queueing
  builds with tools such as xq.
---

# Outline

| # | Section | Words | What it covers |
|---|---------|------:|----------------|
| 0 | Title | ~10 | |
| 1 | Intro | 180 | One agent vs several; the article's two parts (one task split between agents, several tasks at once); the author's setup as an example of the idea, not a published tool; provider-agnostic, model names only as examples. |
| | *Part 1: one task, several agents* | | |
| 2 | The cost of switching between agents | 340 | Token multiplier (Anthropic numbers), cold start, no shared cache, lossy handoffs, coordinator context, latency. When a split is worth it. Diagram: subagent context. |
| 3 | When a clean context is worth paying for | 400 | Lost reasoning is usually a cost, sometimes the goal. Review: the model is biased to its own decisions and protects them even when far from optimal; repeated rounds; getting unstuck; long sessions. The handoff still has to carry requirements and result. |
| 4 | Discovery, implementation and review with different models | 330 | Which model fits each role; handoff through files; model tiers per role (Anthropic models as an example). Diagram: roles. |
| | *Part 2: several tasks at once* | | |
| 5 | Why run several tasks in parallel | 350 | Parallel prototypes, waiting for design/product/external dependencies/approvals, keeping a task's state in its worktree, reviewing other people's code in its own worktree with its own agent; the person as the limit. Diagram: timeline. |
| 5a | Planning for parallel work (subsection) | 230 | Independence is planned in discovery: spec vs build dependencies, tracks, waves; a one-task wave is a bottleneck, fix it in the plan. Diagram: tracks and waves. |
| 6 | One worktree per task | 450 | Worktree + branch per unit of work, the example setup's layout, slots and dependencies, squashed landing, cleanup checks, conflicts and tracks. Diagram: worktrees. |
| 7 | Build isolation and cleanup | 400 | Ports, databases; per-worktree values in `.env`; DerivedData keyed by path and left behind; `-derivedDataPath`; package caches. Diagram: DerivedData. |
| 8 | Queueing builds | 280 | Competition for CPU, memory and simulators; xq. Diagram: build queue. |
|   | **Total** | **~2,730** | Over the 2,500 target. |

## Notes
- Sample project: `~/Projects/agentic_flow` (README, `docs/design.md`). Don't link it.
- Provider-agnostic: model and tool names only as labeled examples; the example setup is not named.
- Diagrams are hand-written SVGs in `assets/multi-agent-workflow/`.
- No conclusion section.

## Reading list
1. How we built our multi-agent research system. Anthropic, Jun 2025. https://www.anthropic.com/engineering/multi-agent-research-system — agents ~4× chat tokens, multi-agent ~15×; worth it only for high-value, parallelizable tasks. [2]
2. Don't Build Multi-Agents. Cognition, Jun 2025. https://cognition.com/blog/dont-build-multi-agents — parallel writers make conflicting decisions. [2]
3. Multi-Agents: What's Actually Working. Cognition, Apr 2026. https://cognition.com/blog/multi-agents-working — read-only subagents work, writes stay single-threaded. [2, 4]
4. Claude Code docs: subagents. https://code.claude.com/docs/en/sub-agents [4]
5. Run parallel sessions with worktrees. Anthropic docs. https://code.claude.com/docs/en/worktrees [5]
6. xq. https://github.com/freddi-kit/xq — build queue and simulator lender for one Mac. [7]

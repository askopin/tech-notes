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
| 1 | Problem: existing code vs a new project | 150 | Why working in an existing codebase is different from generating a new project: the agent starts without knowledge of the code, conventions and history, and a change has to fit what is already there. Leads into how to give the agent the information it needs without wasting tokens and time. |
| 2 | How the agent learns the repository | 240 | What the agent reads first and why, and whether this differs between models and harnesses. Whether to delegate search to a weaker model or a subagent, or whether the coordination overhead is too big. What project docs and instruction files for agents can tell it; best practices for project-structure hints. Code structure across files and anything language-specific. Learning conventions from existing code. The context limit: the agent can't read everything, so exploration has to be targeted. Sidenote: cross-repo dependencies and external documentation. |
| 3 | Finding the relevant code | 200 | Text search, symbol and reference search, following the call chain from an entry point (route, CLI command, UI handler), using tests as examples of how the code is used. What the person can give to speed this up: file names, an error message, a stack trace. An overview of project-indexing tools (graph representations) and whether modern agents need them; benchmarks if available. |
| 4 | Legacy code | 200 | What makes legacy harder: few or no tests, implicit conventions, dead code, outdated docs. How to keep the agent from copying legacy practices. Practices: tests that record current behaviour before changing it, small steps, keeping the existing style instead of rewriting. |
| 5 | The Plan → Code → Review loop | 280 | What each step produces and where the person checks it: the plan (files to change, approach, impact on other code and on non-code parts such as config, data, migrations and public API, risks) is the cheapest place to catch a wrong direction; code is written against the approved plan; review compares the result with the plan. When to go back to the plan instead of patching the code. How to prevent endless looping and when to stop. Benchmarks if available. Illustrated with one small example task. |
| 6 | Git and diffs | 220 | A branch per task, small commits as checkpoints and rollback points, the diff as the main review surface, `git log` and `git blame` as a source of context about why the code is the way it is. Sidenote: huge monorepos. |
| 7 | Conclusion | 90 | A short summary and a suggested next step for the reader. |
|   | **Total** | **~1,390** | Within the 1,200–2,000 range. |

## Notes
- Sections 2–3 (exploration) and 5 (the loop) are the core.
- Visuals: one diagram of the Plan → Code → Review loop (5); optionally an impact checklist as part of the plan (5).
- Section 5 can link to the SDD article (`sdd-intro`), where spec → plan → tasks → implement is described; keep the overlap small.

## Reading list
Sorted by relevance. Mostly for section 2; the number in brackets says which sections an item also serves. Items marked *dated* are useful for the idea, not the numbers.

### Search, indexes and navigation
1. How Claude Code works in large codebases. Anthropic, May 2026. https://claude.com/blog/how-claude-code-works-in-large-codebases-best-practices-and-where-to-start — why agentic search instead of an index. [2, 6]
2. SWE-grep. Cognition, Oct 2025. https://cognition.com/blog/swe-grep — a small fast model for retrieval; returns file and line ranges, not summaries. Cognition's own evals. [2, 3]
3. Improving agent with semantic search. Cursor, Nov 2025, *dated*. https://cursor.com/blog/semsearch — embeddings + grep beat grep alone (+12.5% avg). [3, 2]
4. Set up Claude Code in a monorepo or large codebase. Anthropic docs. https://code.claude.com/docs/en/large-codebases — per-package files, excluding generated code, LSP, sparse checkouts, sibling repos, code-search index over MCP. [6, 2]
5. Aider repo map. Paul Gauthier. https://aider.chat/docs/repomap.html — tree-sitter symbol map ranked by references, fitted to a token budget. [3, 2]
6. Code intelligence plugins. Anthropic docs. https://code.claude.com/docs/en/plugins/code-intelligence — LSP symbol search instead of text search. [2: language-specific, 3]
7. Multi-Agents: What's Actually Working. Cognition (Walden Yan), Apr 2026. https://cognition.com/blog/multi-agents-working — read-only search subagents work, writes stay single-threaded; cheap primary model failed. Background: "Don't Build Multi-Agents", Jun 2025, https://cognition.com/blog/dont-build-multi-agents. [2]
8. Claude Code docs: subagents. Anthropic. https://code.claude.com/docs/en/sub-agents — the read-only Explore subagent and which model it runs on (now the session model, not a cheap one). [2]
9. SWE-agent. Yang et al., Princeton, NeurIPS 2024, *dated*. https://arxiv.org/abs/2405.15793 — tool design for navigation matters; historical. [3]

### Is it worth describing the project in instruction files?
1. Evaluating AGENTS.md. Gloaguen et al., ETH Zurich, Feb 2026 (rev. Sep 2026). https://arxiv.org/abs/2602.11988 — context files didn't generally raise success and cost 20%+ more; repo overviews not helpful. [2]
2. On the Impact of AGENTS.md Files on the Efficiency of AI Coding Agents. Lulla et al., Jan 2026. https://arxiv.org/abs/2601.20404 — on 124 real PRs, ~29% less time and ~17% fewer tokens at the same success rate (correlation). [2]
3. Best practices for Claude Code. Anthropic docs. https://code.claude.com/docs/en/best-practices — the instruction file holds only what the agent can't infer from the code; hard rules go to hooks and CI. [2, 4]
4. How to write a great agents.md. GitHub, Nov 2025. https://github.blog/ai-and-ml/github-copilot/how-to-write-a-great-agents-md-lessons-from-over-2500-repositories/ — six areas, commands first, one real snippet over prose. [2]

### External docs (sidenote)
1. AGENTS.md outperforms skills in our agent evals. Vercel, Jan 2026. https://vercel.com/blog/agents-md-outperforms-skills-in-our-agent-evals — docs the model doesn't know: an ~8 KB docs index in AGENTS.md reached 100% vs 53% baseline. [2: external docs]
2. llms.txt. Jeremy Howard, Sep 2024. https://llmstxt.org/ — proposal for model-readable docs; no evaluation. [2: external docs]

### Background: general context engineering
- Effective context engineering for AI agents. Anthropic, Sep 2025. https://www.anthropic.com/engineering/effective-context-engineering-for-ai-agents — context as a limited budget; instruction file up front, then just-in-time search; compaction; exploration subagents. [2, 3]
- Context Rot. Chroma, Jul 2025, *dated* (GPT-4.1, Claude 4, Gemini 2.5). https://www.trychroma.com/research/context-rot — quality drops as input grows; near-duplicate distractors hurt. Vendor of a vector DB. [2]

### Git: branches, worktrees, commits
1. Run parallel sessions with worktrees. Anthropic docs. https://code.claude.com/docs/en/worktrees — `--worktree`, `.worktreeinclude` copies gitignored files such as `.env`. [6]
2. Worktrees. OpenAI Codex docs. https://learn.chatgpt.com/docs/environments/git-worktrees — Codex also reads `.worktreeinclude`; setup scripts on worktree creation. [6]
3. Conductor docs, Files to copy. https://www.conductor.build/docs/reference/files-to-copy — worktree per task, copies `.env*` by default, honors `.worktreeinclude`. [6]
4. Worktrunk. https://worktrunk.dev/step/ — worktree CLI for parallel agents; `copy-ignored`, setup hooks. [6]
5. Herdr. https://herdr.dev — terminal multiplexer that shows agent state per pane; no built-in worktree management. [6]
6. Extend Claude with skills. Anthropic docs. https://code.claude.com/docs/en/skills — `SKILL.md` as a place for instructions; Agent Skills standard. [6]
7. Checkpointing. Anthropic docs. https://code.claude.com/docs/en/checkpointing — checkpoints miss Bash changes, expire after ~30 days, "not a replacement for version control". [6]
8. Effective harnesses for long-running agents. Anthropic, Nov 2025. https://www.anthropic.com/engineering/effective-harnesses-for-long-running-agents — progress file + git log as memory between sessions; commit at the end of each session. [6]
9. What Makes a Good Commit Message? Tian et al., ICSE 2022. https://arxiv.org/abs/2202.02974 — good = what + why; ~44% of 1,597 messages could be improved; missing why 28% vs missing what 12%; links to issues counted as why. Five Java projects only. [6]
10. Lore. Stetsenko, Mar 2026. https://arxiv.org/abs/2603.15566 — commits record changes, not reasoning; structured trailers for the why. Abstract only. [6]

### Monorepos at big companies (sidenote)
1. Minions, Part 2. Stripe, Feb 2026. https://stripe.dev/blog/minions-stripes-one-shot-end-to-end-coding-agents-part-2 — rule files scoped to subdirectories, global rules rare; prewarmed devbox; tools over MCP. [6]
2. Background coding agents: context engineering (Honk, Part 2). Spotify, Nov 2025. https://engineering.atspotify.com/2025/11/context-engineering-background-coding-agents-part-2 — no search tools, static prompts; migrations. [6]
3. How Meta used AI to map tribal knowledge in large-scale data pipelines. Meta, Apr 2026. https://engineering.fb.com/2026/04/06/developer-tools/how-meta-used-ai-to-map-tribal-knowledge-in-large-scale-data-pipelines/ — ~1K-token context files, "compass, not encyclopedia"; one codebase, small test. [6]
4. Introducing Nova. Dropbox, May 2026. https://dropbox.tech/machine-learning/introducing-nova-our-internal-platform-for-coding-agents — sandbox per session on a monorepo snapshot; local AGENTS.md; Bazel validation. [6]
5. Efficient software factory. Uber, Aug 2026. https://www.uber.com/blog/efficient-software-factory/ — MCP gateway, tool search, context graph. [6]
6. Contextual agent playbooks. LinkedIn, QCon AI, Sep 2026. https://infoq.com/presentations/linkedin-context-engineering — code search over ~1,000 repos as an MCP tool. [6]
7. How is Google using AI for internal code migrations? Google, Jan 2025. https://arxiv.org/abs/2501.06972 — Code Search + Kythe to find locations, build and tests to validate; migrations. [6]

---
title: "Multi-Agent Workflows: Roles, Models, Worktrees and Builds"
---

# Multi-Agent Workflows: Roles, Models, Worktrees and Builds

The [previous article]({{ site.baseurl }}/ai-coding-existing-project/) described one agent working through a task in a Plan → Code → Review loop. The next step is to split that work between several agents: one explores and plans, another writes the code, a third reviews it, and several such tasks run at the same time.

These are two different things, and the article covers them in this order. The first is splitting one task between agents: every handoff costs tokens and loses information, so it has to pay for itself, and sometimes losing information is exactly the point. The second is running several tasks at once: several agents working on one repository need separate checkouts, and several builds running at once need separate build folders, cleanup and some kind of queue.

As an example I use my own setup: a set of scripts and agent instructions that runs a project as a queue of tasks worked on by several agents. It is tied closely to the tools I use (my coding agent, the [herdr](https://herdr.dev) terminal multiplexer and [OpenSpec](https://github.com/Fission-AI/OpenSpec)), so I don't publish it; take it as an illustration of the ideas, not as a tool to install. Model and tool names below are examples too: the approach doesn't depend on a particular provider.

## The cost of switching between agents

Every agent starts with an empty context. Whatever the previous agent learned about the code, the new one either receives as a written handoff or finds again by reading the same files. Both cost tokens, and the second also costs time.

Anthropic gives a rough scale in its [write-up on the multi-agent research system](https://www.anthropic.com/engineering/multi-agent-research-system): an agent uses about 4 times more tokens than a chat, and a multi-agent system about 15 times more. Most of the difference is the same material read again by each agent. Prompt caching doesn't help much here either: the cache works on a shared prefix, and a fresh agent with its own system prompt and its own instructions shares little with the session that started it.

![A subagent reads a lot in its own context and returns only conclusions to the coordinator]({{ site.baseurl }}/assets/multi-agent-workflow/subagent-context.svg)

The handoff itself loses information. The agent that did the work knows why it rejected an approach and which file turned out to be irrelevant; the summary it writes for the next agent keeps only the conclusions. Cognition's [Don't Build Multi-Agents](https://cognition.com/blog/dont-build-multi-agents) describes the result: agents working in parallel on parts of one task make conflicting decisions, because none of them sees what the others decided.

The coordinator pays too. Each subagent's report goes into the coordinator's context, so ten subagents returning a page each fill the context the delegation was meant to save. And each step adds latency: a fresh agent spends its first several turns on orientation before it does any useful work.

So a split is worth it when the parts are really independent, or when the clean context is the point:

- read-only research, where the subagent reads a lot and returns a few lines ([Cognition's later post](https://cognition.com/blog/multi-agents-working) reports that this works, while parallel writers to the same code still don't);
- independent tasks that touch different parts of the code and can run side by side;
- review and other checks, where the fresh context is the reason to split (next section).

For a small change, one agent with one context is cheaper and faster.

## When a clean context is worth paying for

The first section treats lost reasoning as a cost: the next agent doesn't know why an approach was picked or rejected. Most of the time that is a loss. In some cases it is exactly what you want to get rid of, and then the clean context is worth the extra tokens.

**Review.** A model that made the decisions tends to be biased towards them. Ask it to review its own work in the same session, and it reads the code through its own reasoning: it remembers what it meant to write and checks that, instead of what is actually there. When it does find a weak spot, it explains why the choice was reasonable and protects it, even if the decision is far from optimal. Handing the reviewer the author's reasoning has the same effect in a milder form: the reviewer starts from the author's conclusions and looks for confirmation. A reviewer with a clean context sees only the spec or plan and the diff, the same as a human reviewer would, and judges the result, not the intentions.

**Repeated review rounds.** After a fix, the next review should start fresh again. A reviewer that remembers its previous comments checks whether they were addressed, and stops looking at the rest of the code.

**Getting unstuck.** An agent that has spent an hour on a bug has a context full of hypotheses it already tried, and it keeps circling around them. A fresh agent with a short description of the symptom and what was ruled out often finds a different direction, because it isn't anchored on the first explanation.

**Long sessions.** A long implementation session ends with a context full of file contents, test output and failed attempts. A review done in that context is done by a model that recalls less of what it reads.

A clean context has a price besides tokens: the new agent knows only what it was given. So the handoff has to carry the requirements and the result, and leave out only the reasoning. A reviewer that gets only a diff, without the plan, can check code style but not whether the change does what it should. And a fresh implementer working from a vague plan will rediscover everything the planner already knew, which is the cost from the first section without the benefit.

## Discovery, implementation and review with different models

The three steps of the loop need different things from a model.

**Discovery and planning** need the strongest model. This is where the agent reads the code, asks the person questions, weighs approaches and writes the plan. A mistake here is the most expensive one, because everything after it builds on the plan. The step is also short compared to implementation, so a slow and expensive model costs less in total than it seems.

**Implementation** against a good plan is mostly mechanical: the files, the approach and the checks are already written down. A cheaper and faster model handles it well, and this is where most of the tokens go, so the savings are real. If the cheaper model keeps getting stuck, it usually means the plan is not detailed enough, not that the implementation needs a stronger model.

**Review** needs a model that is at least as strong as the implementer and, as described above, a clean context in every round. A spec review is worth the strongest model: a gap in the spec costs more than a bug in the code.

![Discovery writes the spec, the implementer works from it, a fresh reviewer checks the diff against it]({{ site.baseurl }}/assets/multi-agent-workflow/roles.svg)

For this to work, the handoff between the steps has to go through files, not through the chat: the plan or spec, the task list, a progress file. A file can be read by any agent, survives a restart and can be checked by the person. An instruction passed only in a prompt is lost the moment the session ends.

In my setup, each kind of agent runs on a fixed model tier:

| Agent | Model tier | Context |
|---|---|---|
| Discovery, spec, maintenance | strongest | own session, talks to the person |
| Spec reviewer | strongest | fresh subagent each round |
| Implementer | cheaper, faster | subagent inside the build worker |
| Implementation reviewer | cheaper, faster | fresh subagent each round |

As an example, with Anthropic models that is Opus for the strongest tier and Sonnet for the cheaper one; other providers offer similar pairs of a large and a mid-size model. The models are pinned per kind of agent, so the person's default model doesn't change how a task is built. Reviewers never commit; they return a report, and the worker decides what to fix.

## Why run several tasks in parallel

So far the article has been about splitting one task between agents. Running several tasks side by side is a different question. It costs the same tokens per task, and it pays off for reasons that have little to do with tokens.

**Parallel prototypes.** When it's not clear which approach is right, two or three agents can build rough versions of different approaches at the same time. Comparing working prototypes is faster and more reliable than arguing about a design on paper, and the prototypes that lose cost only tokens. Each prototype needs its own branch and checkout, so they don't overwrite each other.

**Waiting for people.** A task often stops for reasons outside the code: a question to design or product, an API key or access to another team's service, a decision from someone who is on vacation, an approval before merging. In a single-task workflow these pauses are idle time. With several tasks open, the agent switches to another one while the first waits.

![Tasks interleave: while one waits for people, another one is worked on]({{ site.baseurl }}/assets/multi-agent-workflow/parallel.svg)

**Coming back to a task.** A pause can last days. If the task lives in the main checkout, it has to be stashed or committed half-done to free the checkout for something else, and coming back means restoring the state and explaining it to the agent again. If it lives in its own worktree, everything stays where it was: the branch, uncommitted changes, the plan and progress files, the build output, and the terminal tab with the agent session. Coming back takes a minute.

This is the main reason I keep tasks in separate worktrees even when only one agent runs at a time: switching between tasks becomes cheap for me, not only for the agents.

**Reviewing other people's code.** A colleague's pull request is one more task of the same kind. It gets its own worktree on the PR branch and its own agent to help with the review: walk through the change, build it and run the tests, find where the new code is called from, draft comments. My ongoing work is not touched: nothing to stash, no branch switch, no rebuild of my checkout afterwards. The review agent doesn't see the context of my own tasks either, so it starts with a clean one. When the review is done, the worktree goes away together with its build output.

The limit is the person, not the machine. Every running task produces questions, plans to approve and diffs to read, and each switch costs me a few minutes of remembering where the task was. Past a certain number of active tasks, agents sit idle waiting for answers, and the reviews I do get shallower.

### Planning for parallel work

Parallel writes pay off only when the tasks are independent, and independence doesn't happen by itself: it has to be planned before the first agent starts. In my setup this is part of discovery. Once the work is split into tasks, each task gets two lists of dependencies:

- spec dependencies: tasks whose decisions this spec has to read first, such as a data model or an API contract;
- build dependencies: tasks whose code has to be merged before this one can be built.

The tasks are also grouped into tracks: thematic lanes such as data, API and UI, chosen so that tasks in different tracks rarely touch the same files. From the dependencies a script computes waves: sets of tasks that are ready at the same time and can be started together.

![Tasks grouped by track and wave; a wave with one task blocks everything after it]({{ site.baseurl }}/assets/multi-agent-workflow/tracks.svg)

The waves show where parallel work is possible and where it isn't. A wave with a single task is a bottleneck: everything after it waits for that one task, however many agents are free. Such spots are cheaper to fix in the plan than to discover when the agents are already idle, for example by splitting the blocking task, or by agreeing on an interface first so that the tasks that depend on it can start against it.

## One worktree per task

Several agents can't share one checkout: one switches the branch while the other is building, or two of them edit the same file. Git worktrees solve this. Each worktree is a separate directory with its own branch and its own working files, backed by the same repository, so creating one is fast and doesn't copy the history.

My setup is built on a simple idea: the project is a queue of tickets, and each ticket goes through two stages, spec and build. Every stage of every ticket, plus discovery and maintenance runs, becomes a separate unit of work with:

- its own worktree at `~/worktrees/<project>/<kind>-<id>`, on a branch such as `build/<id>`;
- its own terminal workspace with the agent running in it, where I answer its questions;
- a copy of the `.env` files, which are not in git and so are missing from a fresh worktree.

![The main checkout with the coordinator, and one worktree per unit of work, all sharing one repository]({{ site.baseurl }}/assets/multi-agent-workflow/worktrees.svg)

A coordinator session in the main checkout shows what is ready to start and launches workers, but doesn't wait for them. The number of workers is limited per stage: specs need the most conversation with me, so fewer of them run at once than builds. Each ticket lists what it depends on, separately for spec and build, so a build doesn't start before the spec it implements has landed.

The agent commits freely on its branch. When the stage is done, it lands as one squashed commit on `main`, and the individual commits are kept under a separate ref in case I need the history. Stages I mark for manual review wait for my approval before landing.

Cleanup is a separate step with checks: the branch must have landed on `main`, the worktree must be clean, and the `.env` files are compared with the main checkout before removal, so a secret the agent changed is not silently lost. Discarding unfinished work needs explicit confirmation.

Parallel branches still meet on `main`. Two agents that change the same files in parallel produce conflicts at landing time, and resolving them takes more context than either agent has. Most of this is handled in planning, as described above: tasks that need each other's code don't run at the same time, and tracks keep parallel tasks in different parts of the code. Before landing, the worker rebases its branch onto the current `main`; any conflict outside its own ticket file stops the landing for the worker to resolve, so it never reaches `main`.

> Note: Many agent harnesses have built-in worktree support, for example the `--worktree` flag in Claude Code. They cover creating the worktree and copying gitignored files, but not what happens to build output, which is the subject of the next section.

## Build isolation and cleanup

A worktree separates the source files. It doesn't separate anything the build writes outside the repository: caches, generated files, local databases, ports used by dev servers. Two agents that run the same dev server on the same port, or migrate the same local database, break each other's work even in separate worktrees.

The usual fix is to give each worktree its own values for everything shared: a port, a database name, a cache directory. The script that creates the worktree can write them into the worktree's `.env`, for example a port derived from the ticket id, so that every agent picks them up without extra instructions.

Xcode shows the other side of the problem. By default, build output goes to `~/Library/Developer/Xcode/DerivedData/<Project>-<hash>`, where the hash comes from the path to the project. Every worktree has a different path, so each one gets its own DerivedData folder: a full set of intermediate files, indexes, built products and resolved Swift packages, often several gigabytes per project. `git worktree remove` deletes the worktree and leaves this folder behind. With a few worktrees a day, DerivedData grows by tens of gigabytes a week, and nothing ever removes it.

The fix is to keep build output inside the worktree:

```sh
xcodebuild -scheme MyApp -derivedDataPath build/DerivedData build
```

![Default DerivedData leaves a folder behind for every removed worktree; a path inside the worktree is removed with it]({{ site.baseurl }}/assets/multi-agent-workflow/derived-data.svg)

With `build/` in `.gitignore`, the build artifacts live and die with the worktree. Put the command into the project's instruction file or into a build script the agents use, so that no agent falls back to the default location.

The trade-off is that every new worktree starts with a cold build. Two things reduce it:

- Swift packages can be resolved into a shared folder with `-clonedSourcePackagesDirPath`, so each worktree doesn't clone every dependency again;
- a worktree that is reused for several tasks in a row keeps its warm build folder.

The same applies to other toolchains: `node_modules`, Gradle and CocoaPods caches, Python virtual environments. For each, decide whether it lives inside the worktree and is removed with it, or is shared between worktrees and needs a separate cleanup.

## Queueing builds

Separate build folders solve the conflicts over files, not over the machine. Four agents that start `xcodebuild` at the same moment compete for CPU and memory: each build takes several times longer, UI tests time out, and two test runs can boot the same simulator and break each other.

A build queue lets the agents start builds whenever they want and runs them one by one, or a few at a time. [xq](https://github.com/freddi-kit/xq) is one such tool for Xcode, described as "a build queue and simulator lender for one Mac shared by many projects, terminals and coding agents":

```sh
xq run --label "MyApp build" -- xcodebuild -scheme MyApp -derivedDataPath build/DerivedData build
```

![Agents submit builds to one queue; a policy admits them and lends simulators one job at a time]({{ site.baseurl }}/assets/multi-agent-workflow/build-queue.svg)

- All `xq run` calls on the Mac join one queue. By default one job runs at a time; a policy can admit more depending on memory, memory pressure, temperature and CPU load.
- Jobs that write the same DerivedData never run at the same time, and each simulator is lent to one job at a time.
- There is no daemon: the state is a JSON file behind a file lock.
- `xq mcp` exposes the queue to agents as an MCP server, and `xq guide` prints the rules an agent should follow; the README suggests pointing to it from the agent's instruction file (`AGENTS.md` or similar).

The queue makes each build wait, but the total time for all agents is usually shorter, since builds that don't compete for the CPU finish faster, and failed tests are real failures, not timeouts.

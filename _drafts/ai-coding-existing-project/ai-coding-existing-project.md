---
title: "AI Coding Workflow: Working with an Existing Project"
---

# AI Coding Workflow: Working with an Existing Project

## The problem: existing code vs a new project

Most random vibe-coding examples start from an empty folder and a prompt telling the agent to build an app that ~~makes N thousand dollars per month~~ makes customers happy. The agent spins its gears for a while and produces a near-perfect result. Real work rarely looks like that. The code already exists, written by different people (or agents) over several years, and the task is to change it: add a feature, fix a bug, improve performance.

Each agent session starts with no knowledge of the code. The agent has no idea where things live, which conventions the team follows, which parts are fragile or why the code looks the way it does. Its output can't be judged on its own either: a change is correct only if it fits the code around it and doesn't break what depends on it.

So, let's take a quick look at how to give the agent the information it needs to successfully finish the task without consuming a small country's monthly budget in tokens, and without dying of old age while it's trying to digest the request.

## How the agent learns the repository

A model can only work with what fits into its context window. A bigger context costs more: each and every byte the agent reads is paid for in tokens, and the bill grows with every turn. And money is not the only issue: the more text the context holds, the worse the model recalls what is in it. This lowers the quality of the result and makes the bill grow even faster. The effect is known as context rot. So the agent can't simply load the whole repository, and unlike an IDE, which builds an index once and keeps it between sessions, it starts each session from scratch.

The first thing the agent loads is the instruction file: AGENTS.md, CLAUDE.md or similar. It should contain enough high-level information to navigate the repository: what the main parts are and where they live. These files can be layered: a root file gives the big picture, and files in subdirectories describe local conventions.

Everything else the agent has to find on its own, and it does that mostly by names: it lists directories, looks at file names and greps for identifiers. With a clear folder structure and file names that tell what's inside, it gets to the right code in a few turns. With `utils2.py` and `helpers/misc/`, it has to open files and read them until it finds what it needs.

The harness matters too: advanced harnesses give the model more relevant context than minimalistic ones, for example through language server (LSP) integration, covered in the next section.

> Note: Some context lives outside the repository, for example checkouts of other repositories the code depends on. Their paths differ from machine to machine, so they don't belong in the shared instruction file. You can describe such dependencies in a local file that is not committed (e.g. list it in `.gitignore` if the file is part of the team convention, or in `.git/info/exclude` otherwise).


## Finding the relevant code

There are two ways to find code in a repository. The first is an index: tools such as [GitHub Copilot](https://docs.github.com/en/copilot/concepts/context/repository-indexing), [Augment Code](https://docs.augmentcode.com/context-services/context-connectors/how-it-works) and [JetBrains AI Assistant](https://www.jetbrains.com/help/air/context-indexing.html) build a semantic index of the codebase and retrieve the relevant chunks at query time (RAG).

The second is agentic search, which is what Claude Code does: "Claude Code navigates a codebase the way a software engineer would: it traverses the file system, reads files, uses grep to find exactly what it needs, and follows references across the codebase." [Anthropic argues](https://claude.com/resources/articles/how-claude-code-works-in-large-codebases-best-practices-and-where-to-start) that this makes RAG-powered tools less reliable: the index reflects the code as it was some time ago, so retrieval can return a function that has since been renamed. Agentic search always reads the files as they are now.

A [much-discussed May 2026 study](https://arxiv.org/abs/2605.15184), "Is Grep All You Need?", gives a second opinion: grep was usually more accurate than vector retrieval when search results went straight into the context, but when the results were delivered as files, vector retrieval won in half of the cases. The benchmark is question answering over long chat histories rather than code, so the question is still open for codebases.

Grep finds text, not meaning. Search for a method called `save` and you get every `save` in the project, including comments, log messages and parts of longer identifiers. LSP integration closes part of this gap. The language server knows the code the way the compiler does, so the agent can jump to a definition, list all references to a symbol, see the call hierarchy or find every implementation of an interface, and after an edit it gets the type errors right away instead of on the next build. This works best in statically typed languages; in Python or JavaScript the server has less to go on and misses dynamic calls. Agents that plug into the IDE also see the open file, the selection and the diagnostics, so you can point at the code instead of explaining where it is.

Tests help as well. They show the calling patterns, the required dependencies and the possible inputs, and usually describe the expected behavior in plain language, at least in the test name. Grep for a domain word like `refund` returns dozens of matches, and a test named `test_refund_rejected_after_30_days` tells the agent which one it's after; running that test with coverage shows the exact path through the code. One caveat: heavy mocking hides real dependencies and adds layers of indirection the agent has to resolve, so integration tests with minimal mocking are more useful here.

> Note: For long research tasks, such as tracing a feature across a large codebase, the search can go to a separate subagent running a cheaper and faster model. It reads as much as it needs in its own context and returns only the relevant files and lines, so the main agent's context stays small. Cognition describes this approach in [SWE-grep](https://cognition.com/blog/swe-grep).

## Legacy code

Legacy code is where the agent's habit of following existing code hurts the most: it sees an old pattern repeated across hundreds of files and multiplies it into hundreds more.

If legacy code has to coexist with modern code, keep them isolated in the file system. Don't mix the two in the same folders, and put a folder-local AGENTS.md into the legacy folder that explains how to treat the code inside. The agent gets this context only when it works in that folder.

Old repositories sometimes have names that tell little about what's inside, or huge files (sometimes over a hundred thousand lines). For such cases, an explicit code map in the form of a lightweight markdown file can help: put it in the repo root and ask the agent to describe the project structure there, listing file names with a description of what's inside. For huge files with meaningless method names, even line numbers often make sense. In my opinion, the best approach to such files is not to edit them at all and just duplicate the content when needed, or at most comment out some lines if code interference can't be suppressed by other means.
See the [Anthropic article](https://claude.com/resources/articles/how-claude-code-works-in-large-codebases-best-practices-and-where-to-start) for more details.

Migration goes step by step. First, record the current behavior with tests, as many as practical. Some code can't be tested as it is, because of global state, hard-wired I/O or dependencies on external systems; then the tests move one level up and compare the outputs of the whole module or process instead of single functions. Then replace one part at a time, keeping the rest working through temporary compatibility interfaces, wrappers and stubs, and remove them once the migration is done. Anthropic's [article on COBOL modernization](https://claude.com/resources/articles/how-ai-helps-break-cost-barrier-cobol-modernization) is a good example of this process with an agent: the agent maps the code and its dependencies, suggests priorities and designs tests that check the new code produces the same outputs as the old one, while people decide what to migrate first and whether the tests are sufficient.

> Note: Codebases with hundreds of thousands of folders and millions of files, exotic languages, or legacy systems on version control other than Git are harder still. They need very specific instructions, deeper planning and, in general, more interaction with a person.

## The Plan → Code → Review loop

For anything bigger than a one-line fix, the work goes in a loop: plan, code, review. It is a lighter version of the workflow described in the [previous article on spec-driven development]({{ site.baseurl }}/sdd-intro/): there is no long-lived spec, just a plan for the task at hand.

**Plan.** The agent explores the code and writes down what it is going to do: which files it will change, how, and what else the change affects. That includes callers and the tests that cover them, but also the parts search doesn't show: configuration, data and migrations, public APIs that other teams depend on. Risks and open questions go at the end. The plan is the cheapest place to catch a mistake: reading half a page takes a couple of minutes, while finding the same wrong turn in a finished diff takes much longer, and fixing it means throwing work away. Many harnesses have a dedicated plan mode, in which the agent can read the code but not edit it.

**Code.** The agent implements the approved plan, building and running the tests as it goes. If something doesn't work out as planned, it should stop and say so instead of quietly changing the approach.

**Review.** The result is checked against the plan: did the agent change what it said it would change, and only that? The diff and the test results are the main inputs here; more on this in the next section.

The steps split well between subagents. A large plan can be divided into tasks, each going to a separate subagent with a fresh context, so no single context gets overloaded with everything the work touched. The reviewer should be a separate agent too, with no access to the implementer's context: a long session already suffers from context rot, and the agent that made a decision is biased towards it, especially when the decision was never written down. The plan is also worth reviewing the same way, by an agent that didn't write it. The steps need different models as well: planning, like the Specify and Plan steps in [SDD]({{ site.baseurl }}/sdd-intro/), needs a heavier model, while the implementation of a well-written plan can often go to a cheaper one.

If the review finds a problem with the approach rather than with the details, go back to the plan. Patching the code instead usually ends in a loop where every fix breaks something else. The same goes for the agent itself: when it tries the same fix for the third time, or the tests keep failing for the same reason, it's time to stop, revisit the plan and bring in a person. Clear completion criteria in the plan, such as which tests have to pass, tell the agent when it is done, but not when it should stop and ask. That needs explicit guardrails, written into the instructions or the plan: a limit on attempts, any deviation from the approved plan, changes outside the planned files, touching risky areas such as migrations, public APIs or security-related code, and editing a test to make it pass. Whatever must never happen without a person, such as running destructive commands, is better enforced by the harness through permissions than left to the agent's judgment.

## Git and diffs

Give each task its own branch. The diff against the base branch then shows exactly what the agent changed, whatever it says it changed, and it is the main input for the review. If the approach turns out wrong, the branch is thrown away without touching anything else. To run several agents in parallel, give each branch its own git worktree: a separate working directory on top of the same repository, so the agents don't overwrite each other's files. Claude Code starts a session in a new worktree with the [`--worktree` flag](https://code.claude.com/docs/en/worktrees), and Codex has a similar feature. Tools such as Conductor and Worktrunk create a worktree per task and clean up after it, and a terminal multiplexer such as Herdr shows which of the parallel agents is working and which is waiting for input. One catch: a new worktree contains only tracked files, so local files such as `.env` are missing. Claude Code, Codex and Conductor copy the gitignored files listed in `.worktreeinclude`; other tools run a setup script. Team conventions for branch names and the base branch can go into the instruction file or a skill, so the agent follows them without being reminded.

Small commits work as checkpoints. Agents have their own undo: Claude Code, for example, saves a checkpoint on every prompt and can rewind the code to it. But such checkpoints are local and temporary, miss changes made through shell commands, and, as the docs themselves say, are not a replacement for version control. A commit after each working step gives a rollback point that outlives the session. Commits also work as memory between sessions: in Anthropic's [harness for long-running agents](https://www.anthropic.com/engineering/effective-harnesses-for-long-running-agents), each session starts by reading a progress file and the git log, and ends with a commit and an update to the progress file. The intermediate commits can be squashed before the merge.

`git log` and `git blame` can tell the agent why the code is the way it is, but only if the commit messages say it. [Tian et al.](https://arxiv.org/abs/2202.02974) define a good commit message as one that explains what was changed and why. In about 1,600 commits from five open-source Java projects, around 44% of the messages could be improved. The most common gap was a missing why (28% on average), twice as common as a missing what (12%). The why can describe the issue (an error scenario was the most frequent single type), the requirement behind the change, or its objective. The authors count a link to an issue or a pull request as a why too, though links can go stale, and the agent may have no access to the tracker. Agent-written messages share the same weakness: the agent sees the diff and describes what changed, but it can only guess the why unless it was there when the decision was made. So the commit message is best written in the same session as the change, with the reasons taken from the plan and the discussion rather than reconstructed from the diff.

### Huge monorepos

[Anthropic's docs](https://code.claude.com/docs/en/large-codebases) list the basics. Exclude the parts you don't work on, such as generated code, vendored dependencies and other teams' folders, from the agent's search. Start the session in the subdirectory you work in, not at the repository root; the agent still reads the instruction files up the tree. A worktree checks out the whole repository by default; in a large one, the `worktree.sparsePaths` setting limits it to the directories you need.

Companies running agents on their own monorepos do much the same. [Stripe's agents](https://stripe.dev/blog/minions-stripes-one-shot-end-to-end-coding-agents-part-2) pick up rule files scoped to subdirectories as they move through the tree, and global rules are kept rare. Meta generated small context files, about 1K tokens each, per area of the code, "compass, not encyclopedia", loaded only when relevant. Most give each session a sandboxed copy of the repository and check the result with the existing build system (Bazel at Stripe, Dropbox and Google). They differ in how the agent finds code: Stripe, Uber and LinkedIn give it code search as a tool, while [Spotify's migration agent](https://engineering.atspotify.com/2025/11/context-engineering-background-coding-agents-part-2) gets no search at all and receives the relevant context up front in the prompt.

## Conclusion

<!--
- What are the main points to take away?
- What should the reader try next?
-->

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

The harness matters too: advanced harnesses give the model more relevant context than minimalistic ones. One good example is Language server (LSP) integration: instead of grepping for a function name, the agent asks where the function is defined and where it is used, and it sees type errors right after an edit.

Some context lives outside the repository, for example checkouts of other repositories the code depends on. Their paths differ from machine to machine, so they don't belong in the shared instruction file. You can describe such dependencies in a local file that is not committed (e.g. list it in `.gitignore` if the file is part of the team convention, or in `.git/info/exclude` otherwise).


## Finding the relevant code

- mention existence of RAG-powered tool for codebase index give examples
- RAG-powered AI coding tools are unreliable since they tend to return stale data (reference to https://claude.com/resources/articles/how-claude-code-works-in-large-codebases-best-practices-and-where-to-start https://arxiv.org/html/2605.15184v1)
cite "Claude Code navigates a codebase the way a software engineer would: it traverses the file system, reads files, uses grep to find exactly what it needs, and follows references across the codebase" here from (https://claude.com/resources/articles/how-claude-code-works-in-large-codebases-best-practices-and-where-to-start https://arxiv.org/html/2605.15184v1)
- a note on LSP integration, mb some ide integrations
- for long research tasks a separate subagents with cheaper model works
- How good do tests help to understand how code is used

## Assessing the impact of a change

<!--
- What can a change affect beyond the lines that are edited?
- How does the agent find callers, shared modules and other dependents?
- Which non-code parts (config, data, migrations, public API) need checking?
- What should the agent report before it starts editing?
-->

## Legacy code

<!--
- What makes legacy code harder for an agent?
- how to prevent agent from copying legacy practices
- How do you change code that has few or no tests?
- Why keep the existing style instead of rewriting?
- How small should the steps be?
-->

- for the large repos with unobvious naming patterns a lightweight markdown file at the repo root listing each top-level folder with a one-line description of what lives there gives agent a table of context

## The Plan → Code → Review loop

<!--
- What does each step produce?
- What should a plan contain, and why is it the cheapest place to catch a mistake?
- How is the code checked against the approved plan?
- When should you go back to the plan instead of patching the code?
- What does the loop look like on one small example task?
- how to prevent endless looping, when to stop
- some benchmarks if there are any availbale
-->

## Git and diffs

<!--
- Why give each task its own branch?
- How do small commits work as checkpoints and rollback points?
- Why is the diff the main thing to review?
- How do git log and git blame give the agent context about why the code is the way it is?
- Add a sidenote about huge monorepos
-->
### Huge monorepos
- refer to https://code.claude.com/docs/en/large-codebases
- ignore files you not work with
- Initializing in subdirectories, not at the repo root. agent still can read relevant data up the tree
- The --worktree flag starts a session in a new git worktree so changes stay isolated from your main checkout. By default it checks out the entire repository. In a large repository use  the worktree.sparsePaths to  check out only the directories you need

## Conclusion

<!--
- What are the main points to take away?
- What should the reader try next?
-->

---
title: "AI Coding Workflow: Working with an Existing Project"
---

# AI Coding Workflow: Working with an Existing Project

## The problem: existing code vs a new project

Most random vibe-coding examples start from an empty folder and a prompt telling the agent to build an app that ~~makes N thousand dollars per month~~ makes customers happy. The agent spins its gears for a while and produces a near-perfect result. Real work rarely looks like that. The code already exists, written by different people (or agents) over several years, and the task is to change it: add a feature, fix a bug, improve performance.

Each agent session starts with no knowledge of the code. The agent has no idea where things live, which conventions the team follows, which parts are fragile or why the code looks the way it does. Its output can't be judged on its own either: a change is correct only if it fits the code around it and doesn't break what depends on it.

So, let's take a quick look at how to give the agent the information it needs to successfully finish the task without consuming a small country's monthly budget in tokens, and without dying of old age while it's trying to digest the request.

## How the agent learns the repository

<!--
- What does the agent read first, and why in that order? is there any difference between models/harnesses
- does it make sense to delegate search to weaker model or cross agent interaction overhead is too big
- What can project docs and instruction files for agents tell it?
- some best practices on how to provide a project structure hints, so agent is more efficient
- mb something on code structure across files, is there any language specific stuff
- How does it learn the project's conventions from existing code?
- Why can't it read the whole repository, and how does that shape exploration?
- Add a sidenote about cross-repo dependencies and external documentation
- Add a sidenote about huge monorepos
-->

## Finding the relevant code

<!--
- How does the agent get from a task description to the files that matter?
- When does text search work, and when is symbol or reference search better?
- How does it follow the call chain from an entry point?
- How do tests help to understand how code is used?
- What can the person give the agent to speed up the search?
- an overview of tools for project indexing (graph representation) and if they are needed for the modern agents
- some benchmarks if there are some
-->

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

## Conclusion

<!--
- What are the main points to take away?
- What should the reader try next?
-->

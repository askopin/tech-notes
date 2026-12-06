---
title: "What Is Spec-Driven Development? A Practical Overview"
status: draft   # outline | draft | ready | published
published_url: ""
---

# What Is Spec-Driven Development? A Practical Overview

## Problem and definition

The key problem we are about to solve is to make requirements accessible by the agents, so SDD to some extent is just a way to include agents into the requirement management process. 
So the goal is to make requirements/intents machine-readable eliminating ambigous wording and create a well-defined process of moving from requirements to the implementation and validation

## The Spec
The core artefact of the SDD-process is, as you probably guessed a spec. So, the feature development process starts with a spec creation. There coulbe multiple approaches of how to build store and manage the specs, we'll see some of them in the tools section. But either your specs are made by an agent or you write them down on a napkin with a nib pen to scan it later, good specs should have a several properties:

- it describes the intention: spec shows not only what properties/behavior system should have but also why do we need them
- be non-ambigous: each statement has one reading. Domain terms are defined once and used the same way everywhere.
- it's testable: for each requirement should be a clear way to validate if it fulfills
- it's complete within a stated scope: it covers edge cases, error states, empty states, concurrency and permissions and also lists explicit non-goals
- it explicitly lists the unknowns: variables not fixed yet, limits that should be discovered during implementattion etc should explicitly listed leaving no space for silent assumptions
- it is well-structured: all specs should follow a strict predictable structure so lookup is never an issue
- it contains no redundant requirements/scenarios: all requirements that already covered or introduce no value into the actual behavior should be dropped
- it's traceable: the code and tests should have a way to be traced to the specs they touch, and specs themselve should refer higher level requirements they implement.
- it's long living: spec should stay relevant after the implementation is completed and be updated on the requirements change, so it could serve as a context for the further changes

## Workflow: spec → plan → tasks → implement -> validate

The regular sdd process usually looks in a following way:

1. Specify

You feed your requirements, thoughts, considerations and limits into the agent and together you create specs via iterative process of asking questions, filling gaps, resolving contradictions etc. During this step you usually less care about implementation details, architecture, tooling etc but focus on the intent, the behavior that emerges from this intent and the potential limitation. Agent could help you to stress-test your idea, find gasps, pitfalls and edgecases.

2. Plan

Here the implementation design is decided, the outcome is a design doc with all key decisions listed: architecture, tools, approaches. For this phase to succeed it's important to provide agent a project context, a well defined architectural standards, know the performance targets and other non-functional requirements.
If different approaches were considered it's a good practice write down a rationale on why the choice was made in way it did.

3. Tasks

A breakdown of general plan into a granular tasks, define milestones, parallel tracks etc. Each task should be something you can implement and test in isolation.

4. Implement

An implementing agent(s) follows tasks one by one. Important to give an agent an instruction of what to do if task can not be fulfilled as it is: find a workaround and highlight on finish or stop and raise the alarm. The right approach depends on the particular team and system.

## Three levels of SDD

The articles determine several "levels" of SDD process:

### Level 1 — Spec-First 

Spec are created for every feature you build, but specs are ephemeral thrown-away documents. All that is actually is introduced at this level is prompt structure. So you pay most of the SDD process cost getting in return just a slightly better prompts. I, personally, would argue that this is NOT an SDD-process in it's core and it does not worth the effort to implement if you are not ready to integrate specs deeper in your processes.

### Level 2 — Spec-Anchored

Specs are kept after the impelementation is done and serve as source of context for the future changes. While giving a lot of benefits this approach introduces several challenges: 
- how to store the specs
- how to keep them updated and consistent
- how to deal with spec inflation

### Level 3 — Spec-as-Source 

Specs are the primary source of truth. The main workflow of introducing any change is updating the spec then agent derives implementation of it. While looking tempting this requires the the extreme spec coverage, a lot of token cost and level of spec detail could become unmaintainable. In my opinion this approach is a trap, a spec becomes actually a code written in a natural language with fuzzy and expensive compiler

## Tool landscape

## Pros

- prevents requiements drift
- allows to preserve not only the behavior but also the intent behind it

## Cons / criticism

- while it at first glance it seems to be that specs are easier to review since they are written in a natural language it's actually surprisingly hard 
- the token overhead is significant

## When to use / not

## Conclusion

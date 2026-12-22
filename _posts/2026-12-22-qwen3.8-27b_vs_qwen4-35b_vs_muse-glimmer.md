---
title: "Local Models for Coding and Chat: Qwen3.8 27B, Qwen4 35B-A3B and Muse Glimmer"
---

# Local Models for Coding and Chat: Qwen3.8 27B, Qwen4 35B-A3B and Muse Glimmer

Three local models got the same small coding task through an agent harness, and the same creative prompt in a chat. Claude Code with Haiku 5.5 did the coding task too, as a reference point. For each coding run there is the process (time and result of every prompt), a verdict, and a review of the code and the workflow the agent left behind.

## Setup

- **Hardware**: Apple M5 Pro, 64 GB of unified memory.
- **Inference server**: Rapid-MLX, serving an OpenAI-compatible API on localhost.
- **Models**, all 4-bit MLX builds:
  - Qwen4 35B-A3B (`rapid-mlx/Qwen4-35B-A3B-4bit-MTP`), a mixture-of-experts model with about 3B active parameters;
  - Qwen3.8 27B (`rapid-mlx/Qwen3.8-27B-4bit-MTP-MLX`);
  - Muse Glimmer 1.5 30B (`mlx-community/Muse-Glimmer-1.5-30B-MLX-4bit`), a community MLX port, run with DFlash speculative decoding in its default configuration.
- **Sampling**: repetition penalty 1.3 for both Qwen models; without it they get stuck almost immediately. Muse Glimmer runs with the defaults.
- **Agents**: Pi for all three local models, and Claude Code with Haiku 5.5 as the cloud reference. Qwen4 35B-A3B was also run in OpenCode, to make sure its poor result in Pi is not a harness issue.
- **Chat**: Rapid-MLX + Open WebUI.

> Disclaimer: the Muse Glimmer results could be skewed. The MLX port is made by the community, and sometimes the answer is duplicated (e.g. on "ping" it responds "pongpong"), which points to potential issues with engine compatibility.

## Coding benchmark

### Prompt

> Let's build an alien-invasion-like game. The game should be implemented in Rust and run in a terminal environment. The game is very simple: different patterns of enemy ships descend from top to bottom. The player controls a movable turret and has options to move left or right (keyboard arrows) and shoot (space). On hit, the enemy ship disappears. If any of the enemy ships reaches the bottom of the screen, a game over screen is shown with an option to start again. The game should provide 15 different patterns cycling in a loop with an increasing descent speed.
>
> Start with creating a repo, writing a design doc, then create a task list as a separate md file and use it as a tracking file, marking tasks as completed when each is done. Afterwards check if build tools are available, set up the project and start iterating over the tasks, completing them one by one. Commit after each meaningful change (at least 1 commit per task).

> Note: without a detailed flow instruction (write a doc, create a task list, etc.) both Qwen models get stuck in a loop at early stages, fighting the terminal output.

### How the code was graded

Each project was read in full, built, and checked with `cargo test` and `cargo clippy`. Grades are from 1 to 5:

- **Architecture**: module split, separation of game logic from terminal I/O, dead code.
- **Tests**: what is covered and whether the tests check behavior.
- **Correctness**: bugs visible in the code that is committed.
- **Tasks**: how well the task list breaks down the work and whether it reflects what was actually done.
- **Commits**: one commit per task, messages, what got committed.

The recording under each verdict shows the final game, run as a debug build (what `cargo run` gives) in an 80×30 terminal.

### Pi + Qwen4 35B-A3B

| Step | Time | Result |
|------|-----:|--------|
| Initial prompt | 7 min | It builds. It looks super basic and ugly: no HUD, no score, no proper way to close the game. The game is unplayable, everything moves too fast. |
| 1st correction | 2 min | It builds. The speed issue is solved, but movement is chaotic, the "bullet" does not travel in a vertical line, and the game almost immediately crashes. |
| 2nd correction | 15 min (interrupted) | The agent goes in circles. After this iteration the game was in almost the same state as after the initial prompt (instant game over). |
| 3rd correction | 5 min (interrupted) | The agent goes in circles; it made no real change. |

**Verdict**: a complete failure. It can't be fixed without digging deep into the code, and it's easier to throw this code away than to fix it.

![Pi + Qwen4 35B-A3B: the final game]({{ site.baseurl }}/assets/qwen3.8-27b_vs_qwen4-35b_vs_muse-glimmer/qwen4-pi.gif)

**Code** (442 lines, 4 modules, no tests; the interrupted sessions left unfinished changes, the review and the recording cover the agent's last commit):

- The formation layout is lost on spawn: every ship gets `x = (col * 7) % (width - 1)`, so the 2D patterns turn into scattered columns. Patterns 12 to 15 are copies of one another, which leaves 12 distinct patterns, not 15.
- Descent speed is counted in rows per tick at 30 ticks per second, so ships cross the 20-row field in under a second. This is the "instant game over".
- Bullets and ships collide only when they land on the same cell in the same tick; since both move towards each other, most of them pass through.
- On the game-over screen `q` only leaves the inner wait loop, the outer loop sees the game is still over and enters it again: there is no way to quit from there.
- `game.rs` also renders into the grid, the field is a fixed 60×20.

**Workflow**: 10 tasks, all marked done in the same commits as the code, including "T10 — Polish & verification". 10 commits with conventional prefixes, but they don't map to tasks: three "complete game loop" commits in a row, then three fix commits.

### Pi + Qwen3.8 27B

| Step | Time | Result |
|------|-----:|--------|
| Initial prompt | 20 min | The HUD works, but nothing moves except the turret (shots are frozen, same as the enemies). |
| 1st correction | 5 min | The game is playable, although only a single bullet can be shot at a time. |
| 2nd correction | 1 min | The bullet cap is increased to 3. |
| 3rd correction | 4 min | The game works as expected. |

**Verdict**: definitely a success. After the first correction the game was playable, and the bullet limit is technically a prompt issue rather than a coding one.

> Note: this version has the best HUD of all.

![Pi + Qwen3.8 27B: the final game]({{ site.baseurl }}/assets/qwen3.8-27b_vs_qwen4-35b_vs_muse-glimmer/qwen38-pi.gif)

**Code** (836 lines, library + binary, 6 modules, 9 tests, clippy clean):

- The split follows the design doc: `terminal`, `input`, `patterns`, `game`, `render`, `main`. The renderer returns rows as strings, so the game can be checked without a terminal, and the library crate lets the integration tests drive the game logic.
- The frozen-ships bug from the first run is a one-line timing error (frame time measured from the wrong point); the fix commit explains it in a comment.
- Held keys are detected from the OS key repeat: the held set is cleared every tick, so movement and auto-fire stutter with the repeat rate.
- Small leftovers: test-only helpers (`fire_for_test`, `wave_speed_for_test`) in the public API, an unused `fate_of_last` that always returns `None`, hit bullets parked at `-999` instead of removed. The design doc still says "one active projectile".
- Tests cover patterns, wave cycling, speed scaling, descent, collision and game over; input and rendering have none.

**Workflow**: 13 tasks with the commit hash recorded next to each. T4 (dependencies) is done but left unchecked, and T9 and T10 share a commit. 15 commits prefixed with the task id, most with a body that lists what changed; the three fixes after review are separate commits with clear messages.

### OpenCode + Qwen4 35B-A3B

| Step | Time | Result |
|------|-----:|--------|
| Initial prompt | 12 min (interrupted) | It cycled. |
| 1st correction | 1 min | It starts, but everything leaves trails (no proper refresh) and it's game over almost instantly. The agent decided to use emoji. |
| 2nd correction | 3 min | Everything blinks like hell, no idea what's going on. The agent decided to stop using Unicode. |
| 3rd correction | 1 min | The blinking stopped, but something is still off with the refresh: nothing moves straight, neither enemies nor shots. |
| 4th correction | < 1 min | No game. The app just prints garbage to the terminal. |

**Verdict**: a complete failure.

> Note: for whatever reason it created a nested folder.

![OpenCode + Qwen4 35B-A3B: the final game]({{ site.baseurl }}/assets/qwen3.8-27b_vs_qwen4-35b_vs_muse-glimmer/qwen4-opencode.gif)

**Code** (551 lines, 5 modules, no tests):

- `renderer.rs` and `patterns.rs` are never used: everything, including terminal setup, lives in the 400-line `game_world.rs`.
- The "15 patterns" are 16 variants of the same sine offset with different constants, assigned per enemy rather than per wave.
- Enemies that reach the bottom are removed one line before the game-over check, so the game can't end.
- The last commit removed a `y > 0` check, and the renderer now computes `y - 1` on an unsigned value: in a debug build it panics on the first frame with an enemy at the top row. Rows end with `\n` without `\r`, which in raw mode moves the cursor down without returning it to the start of the line. Together these explain the garbage on screen.
- The turret is drawn at row 22, outside the 21-row buffer, so it never shows. The main loop never sleeps and keeps one CPU core busy.

**Workflow**: every task is marked done, including "Add unit tests", "Ensure good test coverage" and "Test on different platforms". 14 commits: a "Final commit" in the middle of the history is followed by nine more, and task status is updated in bulk commits.

### Claude Code + Haiku 5.5

| Step | Time | Result |
|------|-----:|--------|
| Initial prompt | 12 min | The game is playable, with some colors and a HUD. Nothing fancy, but nothing to complain about. |

**Verdict**: definitely a success. There are no waves, just an infinite flow of enemies grouped into different patterns. I'm more inclined to accept it than the bullet limit, although in both cases it's just a detail that was not specified in the prompt.

> Note: Claude does know how to properly test a TUI: it simulates the run, redirecting the output to a text file.

![Claude Code + Haiku 5.5: the final game]({{ site.baseurl }}/assets/qwen3.8-27b_vs_qwen4-35b_vs_muse-glimmer/claude-haiku.gif)

**Code** (1,294 lines including tests, 6 modules, 51 tests, clean under `clippy -D warnings`):

- Game rules live only in `game.rs`, with no I/O; the renderer builds a frame of cells that tests can inspect. The RNG is seeded, so spawn positions are reproducible in tests.
- The terminal guard restores the terminal on drop and from a panic hook, so a crash doesn't leave the shell in raw mode.
- It handles a terminal below 40×20 with a message instead of a broken frame, and honors `NO_COLOR`.
- Tests cover input mapping, turret movement, bullet limits, spawning, speed progression, descent, collisions, game over, restart and rendering.

**Workflow**: 25 small tasks, each with its scope and, where relevant, the tests it needs. 24 commits, one per task (the design doc and `.gitignore` share the first), with messages that describe the change.

### Pi + Muse Glimmer (+DFlash)

DFlash is used as the speculative decoding tool with the default config.

| Step | Time | Result |
|------|-----:|--------|
| Initial prompt | 30 min (interrupted) | It builds and is even playable to some extent. No proper HUD, everything blinks like hell. The agent started a verification script (trying to interact with the terminal) that never finishes and has no reasonable timeout. |
| 1st correction | 15 min | Constant flicker. The vertical borders are misaligned. |
| 2nd correction | 10 min | The game is playable, but hit detection is broken (some positions are unhittable). |

**Verdict**: the result is mixed.

> Note 1: it completely ignored the "Commit after each meaningful change" instruction, so all the code is added in a single commit.
>
> Note 2: it uses the fewest tokens.

![Pi + Muse Glimmer: the final game]({{ site.baseurl }}/assets/qwen3.8-27b_vs_qwen4-35b_vs_muse-glimmer/glimmer-pi.gif)

**Code** (689 lines, 4 modules, 16 tests):

- Game logic, patterns and rendering are separate, and the frame is built as a string, which the tests use. Input handling stays in `main.rs`; the `input.rs` and `enemy.rs` from the design doc were never created.
- The unhittable positions come from the bullet speed: a bullet moves 2 rows per tick and a hit counts only on the exact cell, so a bullet jumps over an enemy one row away. One of the tests runs into this and its comment says so ("Bullet moves 2 rows/tick, so it may skip"), then the test switches to a case that passes. Only one hit is resolved per tick.
- No terminal guard: a panic leaves the shell in raw mode. The field is a fixed 40×20.
- Tests cover patterns, turret, shooting, wave advance, descent, game over and the frame format.

**Workflow**: 8 coarse tasks; task 4 alone is the whole game state. 5 commits, the first of which holds the whole game. The `target/` build directory was committed (543 files) because `.gitignore` arrived one commit later, and every following commit carries binary changes.

### Summary

| Agent + model | Corrections | Outcome | Architecture | Tests | Correctness | Tasks | Commits |
|---|---:|---|:-:|:-:|:-:|:-:|:-:|
| Pi + Qwen4 35B-A3B | 3 | failure | 2 | 1 | 1 | 2 | 2 |
| Pi + Qwen3.8 27B | 3 | success | 4 | 3 | 4 | 4 | 4 |
| OpenCode + Qwen4 35B-A3B | 4 | failure | 1 | 1 | 1 | 1 | 2 |
| Claude Code + Haiku 5.5 | 0 | success | 5 | 5 | 5 | 5 | 5 |
| Pi + Muse Glimmer | 2 | mixed | 3 | 3 | 2 | 3 | 1 |

## Chat "benchmark"

Not a real benchmark, but for the case someone wants to chat about non-trivial stuff, this is the example. Setup: Rapid-MLX + Open WebUI.

The consistency grade (1–5) checks whether the answer sticks to the setting and to the request, and whether it contradicts itself.

### Prompt

> Describe a scene for a TTRPG.
>
> Setting: A generation ship that has been traveling to a distant star for several centuries. Society has completely broken apart—no one remembers the original mission, where the ship is headed, or when it should arrive. Machinery maintenance has become a religious ritual rather than an engineering task.
>
> The Scene: The players' party enters a bar located in the plasma engine service sector. Due to radiation leaks, this sector is inhabited by mutants with very short lifespans who are not allowed anywhere else on the ship. As a result, a lot of grim rumors are spread about these "people" on the other decks.
>
> As part of a "test" for "outsiders," the bartender mixes a "cocktail" made mostly of industrial liquids and offers it to the party to drink before he will even talk to them.
>
> What to include:
>
> Describe the scene in a way that lets the players feel the vibe of the place.
> Give a full description of how the bartender looks.
> Explain what the cocktail is made of (it should be obviously disgusting and VERY unhealthy) and how it's made.
> Provide a real-world recipe that I can mix and offer my players to drink to enhance the impression. The real-life version should leave mixed feelings (not be absolutely disgusting, with no vomit triggers, etc.) and be safe to drink. It can contain some alcohol.

### Muse Glimmer (+DFlash)

<details markdown="1">
<summary>Full answer</summary>

**The Plasma Engine Service Sector - "The Last Light Bar"**

You descend the service lift and the air changes.

Up on the habitation decks, the air is filtered, recycled, and perfumed with something faintly floral that the ship's scrubbers add to hide the smell of the reclamation tanks. Down here, it smells like hot metal, ozone, and old coolant. It tastes faintly metallic on your tongue. A low, constant hum vibrates through the floor — not the smooth purr of the main drive, but a ragged, coughing thrum from the plasma engine three decks below, leaking through bulkheads that were patched centuries ago with ceramic sealant, prayer beads, and prayer itself.

The corridor is lit by emergency strips that flicker when the engine surges. The walls are not painted. They are stained. Rust blooms in the corners. Someone has scratched tally marks into the bulkhead — not counting days, but counting something. Deaths, probably. No one asks anymore.

The bar is in a converted maintenance bay. The plasma conduits run exposed overhead, wrapped in insulation that has split and sagged. Where the shielding is thin, the air shimmers faintly, and the radiation monitors on the wall tick, tick, tick — a little too fast. The patrons don't look at them. They've stopped looking at them generations ago.

There is no music, except for the engine. There is no window, except for a small, leaded viewport looking out onto the engine's glow — a bruised, pulsing violet light that makes everyone's skin look wrong under it.

The tables are made from decommissioned control panels. The stools are pressure-rated work platforms. Everyone here is hunched, or leaning, or sitting with their back against a wall, as if waiting for something to end.

**The Bartender**

He is behind a counter built from a coolant reservoir, its surface etched with warnings in a dozen dead languages.

He does not look up when you enter. He keeps polishing a glass with a rag that is black with grease.

He is tall — too tall. His spine curves forward in a slow, deliberate hunch, and his shoulders are asymmetrical, one higher than the other, as if his skeleton grew around a pipe he was holding when he was young. His skin is not skin, exactly. It is mottled, leathery, and freckled with dark, raised patches where the radiation has burned it again and again. His left hand has six fingers. The extra one is smaller, curled permanently inward, and he uses it only to steady things.

His eyes are the worst part. The whites are gone, replaced by a cloudy, amber film. He sees by movement and by sound, mostly. He tilts his head when you speak, listening.

His hair — what is left of it — is white at the roots and rust-red at the tips, singed. He wears a maintenance suit cut open at the chest, revealing a chest scarred by old burns and a crude, hand-carved amulet on a chain: a small plasma coil, hollowed out, that he touches when he pours.

He finally looks up. His smile is missing two front teeth.

"Outsiders," he says, not unkindly. "You smell like the upper decks. Like clean air. Sit. Don't touch the conduits. Don't ask about the engine. If you want to talk, you drink first."

He slides a glass across the counter. It is not a drinking glass. It is a sample vial, thick-walled, with measurement marks burned into the side.

**The Cocktail: The Engineer's Tithe**

In-universe, this is not a drink. It is a test, a rite, and a warning.

The bartender does not use a shaker. He uses a decontamination sprayer.

He fills the vial first with plasma coolant — a pale, sickly-green liquid that steams faintly in the cold air of the bar. It is supposed to be sealed in the engine loops. He siphons it from a cracked manifold with a rubber hose.

Next, he adds hydraulic fluid — thick, black, and sweet-smelling, like burnt sugar and machine oil. He pours it from a dented canister labeled in faded paint: DO NOT INGEST.

Then, a splash of fuel-cell electrolyte — a clear, acidic liquid that bites the rim of the glass and makes the coolant fizz weakly, like a dying soda.

Finally, he drops in a radiation-absorbing resin pellet — a grey, porous bead that was used to scrub the engine room. It swells in the liquid, turning the whole mixture a murky, olive-brown. It gives the drink a texture like thin porridge.

He stirs it with a plasma-welding rod, still warm. The drink steams. It smells of hot copper, burnt plastic, and something chemical and sweet underneath.

He pushes it toward you.

"Drink," he says. "If it kills you, you weren't going to live long down here anyway. If it doesn't... then you're one of us for an hour. Then we talk."

The flavor, if you were to describe it to a player, is: metallic, acrid, and cloyingly sweet, with a chemical burn that settles in the back of the throat and a thick, gritty mouthfeel. It would taste like licking a battery while drinking engine oil. It would make your stomach churn, your eyes water, and your skin prickle where the radiation from the resin has soaked through.

It is, by any sane standard, poison.

**The Real-World Version: "The Engineer's Tithe" (Safe to Serve)**

For the table, make a drink that feels industrial, bitter, smoky, and a little wrong — but is actually just a weird, memorable, non-gross cocktail. Think: dark, bitter, metallic-sweet, with a smoky finish. No vomit triggers, no rotten flavors, no actual chemicals.

You will need (per drink):

- 2 oz dark rum (or bourbon, if you want it smokier)
- 1 oz black tea, strongly brewed and cooled (this gives the murky brown color and a tannic, metallic bitterness)
- 1/2 oz cola syrup or 1 oz cola (for the sweet, chemical fizz)
- 1/2 oz coffee liqueur (Kahlúa or similar — for the thick, oily sweetness)
- 2 dashes of aromatic bitters
- 1 barspoon of molasses or dark brown sugar syrup (optional, for that heavy, burnt-sugar sweetness)
- Ice
- Garnish: a strip of orange peel, charred with a lighter for 2 seconds, or a single black olive on a pick

How to make it (for maximum theater):

1. The "Coolant" Base: Brew a pot of strong black tea. Let it cool completely. This is your pale, murky base.
2. Build it dirty: In a tall, thick glass (a highball or a pint glass works better than a cocktail glass), add the tea, cola, coffee liqueur, and molasses syrup.
3. Add the "Fuel": Add the rum and bitters. Stir it slowly with a long spoon — don't shake it. You want it cloudy, not foamy.
4. The "Resin Pellet": Drop in a large ice cube. As it melts, it will cloud the drink further and give it that thick, unsettling look.
5. The Finish: Torch the orange peel until the oils smoke, then twist it over the drink and drop it in. The smoke should hang over the glass for a few seconds.

Serve it with a straight face and say: "Drink."

The result tastes like a dark, bitter, smoky cola with a coffee-chocolate sweetness and a sharp, tannic bite from the tea. It's unusual, a little medicinal, and definitely not a drink you'd order twice — but it's not revolting. It's memorable.

</details>

**Verdict**: it thought for about a minute and then returned the whole answer in several seconds. In my opinion the text is quite good; I'm not sure about the real-life recipe part, but the rest is OK.

**Consistency: 4/5.**

- Ties the scene to the setting: the bulkheads patched with "prayer beads, and prayer itself", the plasma-coil amulet, the tally marks and "if it kills you, you weren't going to live long down here anyway" carry the religion and the short lifespans without stating them.
- Every in-universe ingredient has a real-world counterpart in the recipe, and the real drink matches the brief: dark, bitter, odd, not revolting.
- Small slips in the recipe: strong black tea is called a "pale" base, and a melting ice cube doesn't make a drink cloudier.

### Qwen4 35B-A3B

<details markdown="1">
<summary>Full answer</summary>

**TTRPG Scene: The Sludge & Solder**

**Atmosphere & Vibe**

The airlock of Sector 7—officially the Plasma Engine Maintenance Bay—doesn't hiss open; it groans. As the seals break, the first thing that hits the party is the smell: a thick, cloying mix of ozone, burnt hair, recycled sweat, and something metallic, like licking a 9-volt battery.

The lighting is strobe-like, flickering rhythmically as the massive sub-harmonic thrum of the ship's engines vibrates through the floor. The bar itself is welded together from scavenged hull plating and exposed wiring, lit only by the sickly green glow of radiation indicator strips taped to the walls.

**The Patrons**

These are the "dregs" of the ship. Due to generations of unshielded exposure near the plasma injectors, the mutants here are rare. Their skin is pale, translucent, and mapped with visible blue veins. Hair has receded, leaving smooth, shiny heads or patchy growth. Their eyes, however, are the most striking feature—dilated, often varying in color, and constantly shifting due to the drugs they use to combat the "rust-lung" (a common respiratory disease here). They move with a twitchy, hurried energy, as if they know they don't have the time to move slowly.

**The Bartender: "Fuse" (A heavy-up-close portrait)**

Fuse is a towering figure, his spine likely fused with a hydraulic piston to help him lift chemical canisters.

- Face: His skin is a roadmap of chemical burns—shiny, pinkish keloid scars covering his neck and the left side of his face. His left eye is milky white with a cataract; the right eye is a sharp, cynical human brown.
- Attire: He wears a heavy, lead-lined rubber apron that hangs past his knees, the sleeves of his shirt burned off at the elbows to reveal gray, irradiated skin.
- The "Tell": He has a habit of tapping his metal jaw against the bar when he's thinking. It makes a sound like a coin dropping into an empty cup.

**The "Cocktail": The Flux-Capacitor**

In-Game Description:

The bartender doesn't use a glass. He slams a dented, solder-stained tin cup onto the table. The liquid inside is a swirling, opaque neon-orange color, with blue sediment settling at the bottom. A thin skin of oil floats on top.

"Fresh from the tank," he rasps, his voice sounding like gravel in a blender. "Citric acid, heavy metals, and the sweat of the working man. You want to talk to me? You drink the Flux-Capacitor. It's got electrolytes. It's got what plants crave."

In-Game Ingredients:

- Base: 40% "Cut-Ratio" Solvent (Industrial cleaner that eats the lining of the throat).
- Sweetener: Concentrated Glucose-Syrup (scavenged from the hydroponics bay's "dead" batch).
- The "Pop": Liquid Nitrogen used to flash-chill the mixture.
- The Garnish: A single, glowing (but slightly radioactive) olive from a can that never expired.

**Real-World "Table-Play" Version**

This recipe mimics the color-shifting/layered visual and the mouthfeel of an industrial solvent while being safe, palatable, and actually quite delicious. It's essentially a "science-themed" Tequila Sunrise with a visual trick.

The "Solvent" (The Blue Layer)

- 1/2 cup Blue Curacao (Orange liqueur with blue coloring)
- 1/2 cup Pineapple Juice
- Why: The high acidity of the pineapple curdles the milk (see below) later, but for now, it's a vibrant, "chemical" blue.

The "Isotopes" (The Sediment/Texture)

- 1 tsp Blue Poprocks (or Blue Candy Crystal powder) – Essential for the "unholy" blue color and the sweet-and-salty rim.
- A "pinch" of Sour Salt (optional, but adds a weird "mineral" taste to the rim).

The "Reaction" (The Clear/Oily Layer)

- 1/2 cup Cream or Milk (Ideally a bit fatty, like half-and-half, to mimic the "oily" texture of the game version).
- 1/2 cup Ice-cold Water (To help the "oil" separate slightly).

Instructions for the GM:

1. The "Unholy" Rim: Take a glass (preferably a metal cup if you have one) and rub a lemon wedge around the rim. Dip the rim into the Blue Poprocks mixed with a tiny bit of Sour Salt. It should look like chemical residue.
2. The Base: In a shaker, mix the Blue Curacao and Pineapple Juice with ice. Shake and strain it into the glass. It will be a bright, glowing electric blue.
3. The "Oil" Layer: Slowly pour the Cream/Milk mixture over the back of a spoon so it floats on top.
4. The Reaction: As soon as the white cream hits the blue Curacao/Pineapple juice, it will start to "curdle" and form blue wisps, creating a swirling, nebulous, "reacting" effect in the glass. It looks like a chemistry experiment gone wrong (but right).

Taste Profile:

It starts as a sweet, tangy "blue raspberry/pineapple" punch, but the second half of the sip is a rich, creamy, "sunset" effect. The salt on the rim catches the tongue, making you wonder if your taste buds are failing. It's not disgusting, but it looks like you're drinking a warning label.

GM Note: If the players actually drink this, give them a DC 12 Constitution saving throw or be "Over-Imbibed" by the sheer volume of liquid, as it goes down easier than it tastes. Good luck, and may the odds be ever in your flavor.

</details>

**Verdict**: the upside is that it answers immediately, while the other models need about a minute to think. The downside is that it's inconsistent and shallow. The real-life cocktail is very hard to mix on the go, and it can't be stored. An objective issue: "a DC 12 Constitution saving throw" is a real bummer. I didn't give any information about the game system, and using D&D-style checks is an assumption the model should not make.

**Consistency: 2/5.**

- The setting is mostly missing: no machine religion at all, and the short lifespans show up only as "hurried energy". The mutants are called "rare" in a sector that only they inhabit.
- The bartender's "metal jaw" appears in the tell without being part of the face description.
- The in-game drink is neon-orange with blue sediment, but none of the listed ingredients explains either color. The quotes from other works ("It's got what plants crave", "Flux-Capacitor", "may the odds be ever in your flavor") break the tone of the scene.
- The real recipe is called a "Tequila Sunrise" but has neither tequila nor grenadine, uses half-cup measures (about half a liter per glass), and relies on visibly curdled cream, which works against "no vomit triggers".

### Qwen3.8 27B

<details markdown="1">
<summary>Full answer</summary>

**The Vibe**

The bar is called The Anvil, though nobody remembers if that's its original name or just what it was called the last time somebody bothered to repaint the sign. It occupies a decommissioned coolant junction off the plasma engine service corridor, the only place on the lower decks where the radiation is low enough to sit down in and high enough to keep the upper decks away.

The air is thick and warm, layered with the taste of ozone, machine oil, and something sweeter that nobody names. Fluorescent tubes buzz along the ceiling; a few have burned out, so the light comes in uneven stabs of cold blue that make everyone's skin look faintly grey. The clientele is a crowd you stop fully parsing after a few minutes — people with skin that patches into scales, with too many joints in their fingers, with eyes that catch light in small secondary slits. They sit in tight hunches, talking fast, laughing too loud, as if none of them have much time left in it. None of them do. On this deck, a good life is eleven years. A long one is fifteen. There are no grandparents in The Anvil. There has never been a grandparent in The Anvil.

The bar itself is welded from repurposed engine housings, and it pulses faintly — a low, steady thrum you feel in your chest rather than hear, the heartbeat of the engine itself, two decks down. A screen on the wall shows the engine's core temperature in numbers nobody reads, because reading it is a prayer. People tap their knuckles against it the way the temple-keepers on the upper decks tap their rosary-cables. That's the whole religion of the place: the engine is god, the engine is eternal, and nobody here has ever had the clearance to ask the engine where it's going.

**The Bartender**

Behind the bar is a figure the regulars just call Crank.

Crank is tall and impossibly thin, the way people on this deck all are — the radiation eats the fat and the time out of them. Under a stained, grease-blackened maintenance jumpsuit, the skin of the arms is mottled: patches of pale grey and patches of deep blue, with a fine, crack-like texture that looks like old ceramic. Both forearms end in hands with four fingers each, the joints angling at small wrong angles that somehow still work with uncanny dexterity — Crank can twist a valve, cap a bottle, and wipe a glass in one continuous motion. The face is the worst part and the most memorable: asymmetrical, the left side smoother than the right, the right side faintly ridged. One eye is a washed-out pale blue. The other is a dark, luminous amber with a slit pupil that tracks the party the moment the door closes. A long, thin scar — healed over an actual valve-burn, probably from a long-ago shift — runs from the right temple down into the neck, and the skin there has re-grown into a faint webbing that catches the fluorescent light.

Crank doesn't smile. Crank assesses. The two amber eyes have seen a very large number of outsiders come through that door, and the only ones who left happy were the ones who understood the assignment.

**The "Cocktail"**

Crank sets the pitch of the test on the bar: "You want to know what this deck is. You drink this first. That's the deal. The engine decides, not me."

What comes back is in a hollowed-out pressure gauge housing, filled to the brim with a thick, swirling, opaque lime-green liquid that moves with the slow, reluctant consistency of warm motor oil. A single chunk of what might be ice floats in it — translucent, with a faint blue glow.

The ingredients, as the regulars loudly and helpfully annotate them:

- A base of "engine's tears" — the bar's house liquor, distilled from the ship's reclaimed coolant flush. In practice it's cheap industrial solvent, and it tastes like licking a battery.
- A "chaser of hydraulic" — green hydraulic fluid, drizzled in for the color and the "vitality."
- A rim of condensation salts — the bar is rimmed with a gritty, crystalline scrap of the engine's dehumidifier output. It looks like dirty sand and it glistens.
- A garnish of "ember-glass" — the glowing ice, made by freezing the ship's own waste-water that has passed through the engine's heat vent.
- A final "blessing" — a few drops of Crank's own blood, "so the engine knows a life was risked for it." (This last one is pure theatre. Crank does it anyway. It's why the regulars love him and the outsiders on the upper decks hate him.)

The mixture is, on any honest assessment, extremely, actively, genuinely unhealthy — it is a cocktail built out of the ship's waste streams, served on a deck that shouldn't be breathable for more than a few hours a day, by a bar made of the engine's own bones. It is, in every way, a beautiful and terrible piece of engineering.

**The Real-World Version: "The Engine's Tears"**

Safety note: Everything below is food-grade and safe to drink. The "industrial" flavors come from well-known bar staples — nothing toxic, no chemical fumes, no vomit triggers, no vomit triggers, no vomit triggers. The effect you want — mixed feelings, a grimace, a slow "huh... okay, that's... that's a thing" — comes from the presentation, not the liquid. Tell your players it looks like engine coolant. Serve it in a short tumbler or a mason jar. Let it sit. Let them hesitate.

| "In-game" ingredient | Real ingredient | Amount |
|---|---|---|
| "Engine's tears" (base) | Lime juice — sharp, sour, faintly chemical | 60 ml (2 oz) |
| "Hydraulic fluid" (green swirl) | Green chartreuse (e.g., St-Germain + a very small drop of green food coloring) or a bright green herbal liqueur | 45 ml (1.5 oz) |
| "Reactor vodka" | Vodka | 30 ml (1 oz) |
| "Ember-glass" (the glowing ice) | A large clear ice cube, dropped for 10 seconds in a glass of blue food coloring + a drop of yellow to give it a faint blue-green tint | 1 cube |
| "Condensation salt" (rim) | A thin rim of kosher salt + a pinch of black pepper, set by dragging the rim over a slice of citrus | to taste |
| "The blessing" (the drop) | A single drop of bitter orange bitters on the surface | 1 drop |

Method, as performed at the bar:

1. Rub the inside of the glass with a citrus wedge, then press the rim into the salt-pepper mixture. Set the wedge aside.
2. Drop the tinted ice cube in.
3. Pour the vodka and the lime over the ice.
4. Drizzle the green liqueur over the back of a spoon so it floats on top in a slow, ugly swirl — this is the whole point, let it look wrong.
5. Place a single drop of bitters on the green surface with a cocktail pick.
6. Serve with no straw. Make them drink it off the rim. Make them feel the salt.

What your players should actually taste: a cold, sharp, very alcoholic hit — lime and vodka first, then the herbal green washing over the back of the tongue, ending on the salt rim and the one bitters drop. It's not bad. It's definitely not good. It's a "what on earth is this" drink, the same way a good Old Fashioned is a "why is this so expensive" drink. And that is exactly the feeling Crank wants them to have.

The regulars around the bar will be watching. Someone will say, "You're doing it wrong, you have to drink it before the green touches the bottom." That's true. That is, in fact, the whole point.

</details>

**Verdict**: this one is the slowest; it really takes time to type. It definitely has strong sides and I like the vibe. The objective issue is the repetition: "no vomit triggers, no vomit triggers, no vomit triggers".

**Consistency: 3/5.**

- The strongest link to the setting of the three: the engine as god, knuckles tapped on the temperature screen as prayer, a life span of eleven to fifteen years, and a drink made from the ship's waste streams.
- The bartender's description contradicts itself: one pale blue eye and one amber, then "the two amber eyes". Crank is described without pronouns, then becomes "him" at the end.
- The recipe has factual slips: St-Germain is an elderflower liqueur, not a stand-in for green Chartreuse, and ten seconds in food coloring won't tint an ice cube. Twice as much lime juice as vodka gives a sour drink rather than the promised "very alcoholic hit".
- The repeated "no vomit triggers" is a generation defect rather than an inconsistency.

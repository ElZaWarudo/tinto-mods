# Stages: a mechanic

A mechanic runs on Tinto's built-in stages. The repository's `AGENTS.md`
wins over this guide. Read `design/game.md`, every file in `design/decisions/game/`
and the task's contract (`contract.md` in the folder the assignment names)
before anything else.

Always:

- The contract is the scope. Something the contract does not ask for is not
  built, however natural it seems.
- Tuning values (speeds, timings, damage) live in the one file the contract
  names, as exported variables or a resource the designer can edit. Never a
  number repeated in code.
- Game logic that can be tested without a scene lives in a script a test can
  call directly. A node script reads input and calls it.
- You never edit `design/game.md`. What the mechanic settles goes in your
  decision file, `design/decisions/game/<KEY>.md`, by
  `design/decisions/README.md` (create the folder when it is missing).
- Commit the `.uid` file Godot writes beside each script. Never write under
  `addons/gamekit/`.
- Godot prints a `SCRIPT ERROR` line when a script fails. A command that
  printed one did not pass, whatever its exit code. `ERROR` lines about `user://logs` or the root
  certificate store come from the sandbox: ignore them.
- `GODOT` in a command is the name your assignment gives for Godot
  (`godot_console` on Windows, `godot` elsewhere). On Windows never run plain
  `godot`: it returns before it finishes and gives no exit code, so a failure
  looks like a pass.

## `tests`

1. Write one test per acceptance criterion, with the repository's test
   framework and layout. When that is the kit's, a test is
   `tests/<name>_test.gd`; `addons/gamekit/run_tests.gd` explains its format
   at the top and runs one file with
   `GODOT --headless --path . --fixed-fps 60 --script res://addons/gamekit/run_tests.gd -- --file res://tests/<name>_test.gd`. Name each test by the behaviour, in the player's
   words.
2. Test the rule, not the engine: given this state and this input, that
   state. Step physics with a fixed delta; never wait on real time.
3. A criterion about feel or look (the jump "feels snappy") is not a test:
   leave it to the QA scenario and say so in `handoff`.
4. Run the tests: they must fail for the reason the criterion describes, not
   for a missing file. When the script they call does not exist, add a stub
   with its functions doing nothing. In `handoff`: each criterion with its test and how it
   fails now.

## `implementation`

1. Make the tests pass with the smallest change that fits the existing
   scenes and scripts. Follow the repository's node and naming conventions.
2. Never weaken a test to pass it. A test that is wrong is a finding.
3. Write your decision file: the mechanic in one line, its tuning values
   with the file that holds them, and the input actions it uses.
4. Build the scene the contract's QA scenario names, when it does not exist:
   the smallest scene that shows the mechanic, with nothing else in it.
5. Run the targeted test command the assignment gives. In `handoff`: what
   changed and why, per file.

## `review`

Read the diff against the contract. Findings are defects, each with its file
and line:

- a criterion with no test, or a test that would pass without the change;
- behaviour the contract did not ask for;
- a tuning value outside the file the contract names;
- logic that only runs inside a scene when a plain script could hold it;
- a signal connected and never disconnected, a node freed while in use, work
  done every frame that an event could trigger.

## `qa`

You change nothing in the worktree. You write one record, `<KEY>.md`, in your
QA folder, by Tinto's QA record guide for a record that is not about a UI.

1. Run the repository's test command. Record the counts.
2. Run the contract's scenario, once per input script it names:

   ```
   GODOT --path . --fixed-fps 60 --script res://addons/gamekit/capture.gd -- --scene <res://scene.tscn> --out <your QA folder> --name <KEY>-<n>-<slug> --shots <frames> --input "<frame>:press:<action>,<frame>:release:<action>"
   ```

   It needs a display: it does not run with `--headless`. Shots start at
   frame 2. Each is saved as `<name>-f<frame>.png`. A `SCRIPT ERROR` line in
   the output means the scene broke while it ran: the scenario fails, even when
   the captures were saved.
3. When you have the `godot` tool, run the same scene once with
   `run_project` (the worktree's absolute path and the scene), read
   `get_debug_output` after a few seconds, and always end with
   `stop_project`. An error there is a problem. Use none of its tools that
   change the project (`create_scene`, `add_node`, `load_sprite`,
   `save_scene`, `update_project_uids`, `export_mesh_library`), and never
   `launch_editor`. Without the tool, skip this step: the captures are the
   evidence.
4. Look at every capture. For each acceptance criterion, say what the capture
   shows and whether that is what the criterion describes.
5. The record: the header table, one section per scenario with its command
   and captures, and the matrix criterion → test or capture → pass / fail /
   not verified with the reason. A criterion about feel is `not verified`
   unless the captures settle it.
6. End the record with **For you to play**: the command that runs the scene
   (`godot --path <the worktree> <res://scene.tscn>`, with plain `godot`: it is
   for the user, who needs no exit code), the two or three
   inputs that show each criterion about feel, and the file and names of the
   tuning values the user can change and run again.

Return `blocked` with `blocked_by: "environment"` when Godot cannot open a
window on this machine.

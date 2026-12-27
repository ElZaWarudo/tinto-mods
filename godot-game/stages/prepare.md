# Stage: prepare the repository

The repository's `AGENTS.md` wins over this guide. `MOD` is the folder that
holds this workbench; the assignment gives its absolute path.

`GODOT` in a command is the name your assignment gives for Godot
(`godot_console` on Windows, `godot` elsewhere). On Windows never run plain
`godot`: it returns before it finishes and gives no exit code, so a failure
looks like a pass.

## `implementation`

**First, the Godot project.** With no `project.godot` in the repository, this
is a new game and you create it:

- Copy `MOD/template/project/` to the repository's root: `project.godot` and
  an empty starting scene, `scenes/main.tscn`. Never replace a file that is
  already there.
- In `project.godot`, set `config/name` to the game's name (the repository's
  folder name when the assignment gives none) and the base resolution, with
  the window override at a whole multiple of it. Keep the input events and
  rename their actions to the ones the game uses; remove the ones it does
  not. For a 3D game, make the scene's root a `Node3D` and remove the
  `[rendering]` section.
- Say in `handoff` that the project is new, and which of these values came
  from the assignment and which are defaults.

Then, in every repository:

1. Copy `MOD/template/addons/gamekit/` to `addons/gamekit/` unchanged.
2. Copy `MOD/template/design/` to `design/` where a file does not exist yet.
   Fill each section from what the assignment gives (the user's answers) and
   from what the repository already shows (`project.godot`, existing scenes
   and assets). Leave `TBD` where neither says. Never invent a pillar, a
   character or a style. When the ficha describes a milestone, its slice,
   tasks and cut list go in `design/plan.md`, and what it says was discarded
   goes in the bible file it belongs to.
3. Write `design/palette.hex` from the palette the assignment gives, one
   `rrggbb` per line. With none, leave the file with its comment only.
4. Copy `MOD/template/assets/` to `assets/` where a file does not exist yet:
   the specs' `README.md` and the kit's two samples with their sources.
5. When `design/art.md` names Aseprite, run
   `GODOT --headless --path . --script res://addons/gamekit/check_aseprite.gd`.
   When it fails, return `blocked` with `blocked_by: "environment"` and its
   output: never change the tool in `design/art.md`.
6. Add `.godot/` to `.gitignore` when it is missing.
7. When the assignment says binary assets use Git LFS, add to
   `.gitattributes`, when missing: `*.png`, `*.aseprite`, `*.glb`, `*.ogg`,
   `*.wav` and `*.blend`, each with `filter=lfs diff=lfs merge=lfs -text`.
8. Run each command, in this order. Together they run every kit script that
   needs no display.
   - `GODOT --version` (the kit needs 4.5 or later)
   - `GODOT --headless --path . --quit-after 5`, only when you created the
     project: it starts the game's scene
   - `GODOT --headless --path . --script res://addons/gamekit/make_sprite.gd -- --spec kit-sprite`
   - `GODOT --headless --path . --script res://addons/gamekit/make_audio.gd -- --spec kit-sound`
   - `GODOT --headless --path . --import`
   - `GODOT --headless --path . --script res://addons/gamekit/check_assets.gd`
   - `GODOT --headless --path . --script res://addons/gamekit/contact_sheet.gd -- --spec res://assets/specs/kit-sprite.json --out <the folder the assignment names> --name kit-sprite`
   - `GODOT --headless --path . --fixed-fps 60 --script res://addons/gamekit/run_tests.gd` (it passes with no tests yet)
9. Commit what Godot wrote: each `.import` beside an asset and each `.uid`
   beside a script.
10. In `handoff`: the Godot version, each command with its exit code and any
   `SCRIPT ERROR` line it printed, and the bible sections left
   `TBD`.

Fix what is yours to fix (a wrong path, a missing folder). **A kit script
that fails is a finding, not yours to fix**, unless the assignment names
that script and says to fix it. Then change as little as makes it run, and
record each change in `addons/gamekit/CHANGES.md`: the script, what failed
with its output, and what you changed.

Image, model or audio files that were under `assets/` before this task have
no spec. Write none for them: list each path, one per line, in
`assets/specs/without-spec.txt`, which the check accepts, and give their
count in `handoff`. Never add a file this workbench made to that list.

**Updating the kit.** When the assignment says the repository's kit is older
than the workbench's, copy the scripts and `VERSION` again, keep what
`CHANGES.md` records only where the new script still needs it, and run
step 8. Touch no bible file and no asset.

Return `blocked` with `blocked_by: "environment"` when `GODOT` cannot start.

## `review`

Run the commands of step 8 yourself, and step 5's when it applies. A command that exits non-zero or prints
a `SCRIPT ERROR` line is a finding, with its output. Then check:

- `addons/gamekit/` holds the scripts of `MOD/template/addons/gamekit/`.
  Godot's `.uid` files beside them are expected. Any other difference must
  be in `addons/gamekit/CHANGES.md`; one that is not is a finding.
- `assets/specs/without-spec.txt`, when it exists, lists only files that
  were in the repository before this task.
- Look at the contact sheet: it shows the sample sprite, twice, enlarged.
- No bible section states something neither the user nor the repository
  said. Each such sentence is a finding.

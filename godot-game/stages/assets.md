# Stages: sprites, 3D models and audio

The repository's `AGENTS.md` wins over this guide. Read the bible file your
lane names (`design/art.md` with `design/palette.hex`, or `design/audio.md`)
and every file in its decisions folder (`design/decisions/art/` or
`design/decisions/audio/`) before anything else: what they approve is the
style, and what they reject is what not to try again.

Always:

- **Spec first.** Write `assets/specs/<id>.json` before you produce a file.
- **You make the source, the kit builds the file.** A sprite is an Aseprite
  file or a text grid, as `design/art.md` says for the whole game; a sound is a list of notes, a model is a Blender script. Never draw, edit
  or convert the built file by other means: the check compares a sprite with
  its source.
- **Look or measure before you hand over.** Build, run your check, then read
  the source once more against the brief.
- **Your decision file.** Write `design/decisions/<art or audio>/<KEY>.md` by
  `design/decisions/README.md` (create the folder when it is missing): what this asset settles for later ones (a
  character's colours, a motif, a shape language). When the assignment
  brings a rejection from the user, add it under "Rejected on the way" in
  their words.
- Commit the `.import` file Godot writes beside each asset. Never write
  under `addons/gamekit/`, and never touch another asset's files.
- When a kit script, Aseprite or Blender cannot run, return `blocked`. Never make the
  file some other way, and never report a check you did not run.

Your commands (Tinto runs the repository's checks itself; do not run those).
`GODOT` in a command is the name your assignment gives for Godot
(`godot_console` on Windows, `godot` elsewhere). On Windows never run plain
`godot`: it returns before it finishes and gives no exit code, so a failure
looks like a pass.

```
GODOT --headless --path . --import
GODOT --headless --path . --script res://addons/gamekit/check_assets.gd -- --spec <id>
```

Godot prints a `SCRIPT ERROR` line when a script fails. A command that
printed one did not pass, whatever its exit code: report the line. Report
other `ERROR` lines too, except the ones about resources leaked at exit,
`user://logs` or the root certificate store (the sandbox causes these two).

## The spec

```json
{
  "id": "hero-run",
  "kind": "sprite",
  "brief": "The hero running to the right, six frames, side view.",
  "used_in": "res://actors/hero.tscn",
  "files": ["assets/sprites/hero-run.png"],
  "source": { "tool": "aseprite" },
  "frame": [16, 16],
  "frames": 6,
  "palette": true,
  "hard_alpha": true
}
```

| Field | For | Meaning | Checked by the kit |
|---|---|---|---|
| `id` | all | equals the file's name without `.json` | yes |
| `kind` | all | `sprite`, `model` or `audio` | yes |
| `brief` | all | what the asset is, in one or two sentences | present |
| `used_in` | all | the scene or script that uses it, or `""` while nothing does | no |
| `files` | all | the asset's files, relative to the repository, under `assets/` | each exists, with the kind's extension |
| `source.tool` | all | `aseprite` for a sprite drawn in it, `gamekit` for a text grid or a sound, `blender` for a model, `hand` for a file a person made | present; with `aseprite` or `gamekit`, a sprite equals what its source describes |
| `frame` | sprite | one frame's width and height in pixels | each image's size is a multiple of it |
| `frames` | sprite | how many frames each image holds at least | yes |
| `palette` | sprite | every opaque pixel is a colour of `design/palette.hex` | when `true` |
| `hard_alpha` | sprite | every pixel is fully opaque or fully transparent | when `true` |
| `max_triangles` | model | the triangle budget, from `design/art.md` | yes |
| `seconds` | audio | the shortest and longest length allowed, `[min, max]` | yes |
| `loop` | audio | the file loops | a `.wav` carries its loop points |

Each file has its source under `assets/src/`, by its name:
`assets/sprites/hero-run.png` ← `assets/src/hero-run.aseprite` (or
`hero-run.sprite.txt` for a text grid),
`assets/audio/jump.wav` ← `assets/src/jump.song.json`,
`assets/models/crate.glb` ← `assets/src/crate.py`.

## `sprite`

1. Write the spec from the assignment and `design/art.md`: frame size, frame
   count, view and direction. One file per animation and direction
   (`hero-walk-south.png`). Take every size from the density table of
   `design/art.md`; never a size of your own.
2. Make each source with the tool `design/art.md` names. When it names
   Aseprite and Aseprite does not run, return `blocked` with
   `blocked_by: "environment"`: never draw a text grid instead.

   **Aseprite** (`"tool": "aseprite"`). `check_aseprite.gd` prints the command
   that runs it. You draw with Lua scripts, kept outside the repository, and
   what you commit is `assets/src/<name>.aseprite`:

   ```lua
   local sprite = Sprite(32, 32)
   local body = sprite.layers[1]; body.name = "body"
   local image = Image(32, 32)
   image:drawPixel(12, 8, Color(26, 28, 44))      -- x, y from 0
   sprite:newCel(body, 1, image)                  -- frames from 1
   sprite:newEmptyFrame()
   sprite.frames[1].duration = 0.12               -- seconds
   sprite:newTag(1, 2).name = "walk"              -- tags last
   sprite:saveAs(app.params.out)
   ```

   `<command> -b --script-param out=<absolute path> --script <file.lua>`

   - One layer for each part that moves on its own (body, legs, arms, hair,
     what it carries), so a frame changes one part and not the figure.
   - Set each frame's duration and one tag per animation. Create the tags
     after every frame: adding a frame can stretch one.
   - To correct a sprite, open it (`app.open(path)`) and change it. Do not
     draw it again from nothing: the user may have edited it.
   - Look at it after each step that matters, at its own size and enlarged:
     `<command> -b <file> --scale 8 --save-as <preview.gif>`. The preview
     stays outside the repository.

   **Text grid** (`"tool": "gamekit"`). The format, in full, is in
   `addons/gamekit/sprite_source.gd`; `assets/src/kit-sprite.sprite.txt` is a
   working example.

   ```
   ; hero-run, frame 1 of 6
   size 16 16
   color . transparent
   color k 1a1c2c
   color s f4b41b
   frame
   ................
   .....kkkkk......
   (sixteen rows of sixteen characters)
   ```

   Give each colour a letter you can read: `k` outline, `s` skin, `.`
   transparent. Count every row: one character short is the commonest mistake.

   With either tool:

   - Use only colours of `design/palette.hex`. You never edit
     the palette: when it is empty or lacks a colour the brief needs, return
     `blocked` with the colours you propose.
   - Work the way a pixel artist does: the silhouette first, in one colour,
     and check it reads at this size. Then the large areas of colour. Then
     one shade and one highlight, with the light from the direction
     `design/art.md` names. The outline last.
   - For an animation, write the first frame, copy it, and change only what
     moves. Keep the feet on the anchor row `design/art.md` names and the
     head the same size, so the character does not jitter or change between
     frames. The last frame must lead into the first.
   - A walk is legs and arms alternating through contact and passing poses.
     Shifting the whole figure a pixel is not a walk.
   - Each direction is drawn. A character seen from the north is not the
     south view turned round. Mirror east into west only when nothing on the
     character is one-sided (a scarf, a sword hand).
   - Draw only the animations and directions the assignment asks for.
3. Build and check:

   ```
   GODOT --headless --path . --script res://addons/gamekit/make_sprite.gd -- --spec <id>
   ```

   then your two commands above. For a text grid, the builder names each bad
   row.
4. In `handoff` and in your decision file: for each animation, its frames
   and the time each one stays on screen, the foot anchor, and what moves
   between frames.

**Proposals.** When the assignment asks for proposals, deliver three
different takes on the brief as three single-frame files in one spec
(`hero-a.png`, `hero-b.png`, `hero-c.png`), same frame size and view, and
say in `handoff` what idea each one follows. The contact sheet shows them
together. The round after the user chooses keeps that one, renamed, and
deletes the other two with their sources.

Say so in `findings` when the brief asks for more than fits
at this size (a detailed face at 16 pixels, a painted background):
propose a larger frame, or less detail. Never deliver something you would
call unreadable.

## `audio`

Music and sound effects are both a song source: tracks of notes played by
simple waves (square, triangle, saw, sine, noise). The format, in full, is
at the top of `addons/gamekit/make_audio.gd`; `assets/src/kit-sound.song.json`
is a working example.

1. Write the spec from the assignment and `design/audio.md`: length range,
   whether it loops. Files are `.wav`.
2. Write each source.
   - Music: decide the key, the tempo and the length in bars first, and
     write them in your decision file. Then the bass line, then the chords
     or arpeggio, then the melody, then noise for percussion, one track
     each, one string per bar. Every track must add up to the same number
     of steps: a track that is short leaves a silent end.
   - A loop: `"loop": true`, and the last bar must lead back to the first
     (end on the chord that resolves to the opening one).
   - A sound effect: one or two tracks, under a second. A pitch slide
     (`C5>C3:2`) is a jump, a fall or a laser; a short burst of `noise` with
     `"fade": 1` is a hit or a step; a rising arpeggio of three short notes
     is a pickup.
   - Keep volumes low (0.2 to 0.5 a track) so several tracks do not clip.
   - Name no artist, song or existing soundtrack, and copy no existing
     melody: write your own.
3. Build and check:

   ```
   GODOT --headless --path . --script res://addons/gamekit/make_audio.gd -- --spec <id>
   ```

   then your two commands above. Building takes a few seconds per minute of
   music. A length outside the spec's range means changing the source, never
   the spec.
4. In `handoff`: the spec's path, and for each file its key, tempo, length
   and what each track plays. Nobody has listened to it: say so.

Say so in `findings` when the brief asks for what these waves cannot do (a
voice, a recorded instrument, an orchestra): propose the nearest chiptune
arrangement.

## `model`

Models are built by a script, so the model can be reviewed and rebuilt:
`assets/src/<id>.py`, run with Blender. Without `blender` on the `PATH`,
return `blocked` with `blocked_by: "environment"`.

1. Write the spec from the assignment and `design/art.md`: triangle budget,
   real-world size in metres, which axis is up and forward, materials.
   `"source": { "tool": "blender" }`.
2. Write the script. It starts from an empty scene, builds the mesh with
   `bpy`, assigns materials with flat colours from the palette unless the
   bible says otherwise, applies transforms, puts the origin where the game
   needs it (the base for something that stands on the floor), and exports
   `assets/models/<id>.glb` with `bpy.ops.export_scene.gltf`. Paths are
   relative to the script's own location.
3. Run it: `blender --background --python assets/src/<id>.py`.
4. Run your two commands. Reduce detail in the script when the budget is
   exceeded; never raise the budget.
5. In `handoff`: the spec's path, the triangle count, the size and origin.

## `asset-review`

You change nothing in the worktree. You write one record, `<KEY>.md`, in your
QA folder, by Tinto's QA record guide for a record that is not about a UI.
The user decides from this record whether the asset is right: show it to
them as the game will.

1. Run the two commands at the top, in the worktree itself, not in a copy:
   what the import writes is ignored by git or already committed. A failure, or a `SCRIPT ERROR` line in
   the output, is a problem; record the output.
2. Produce the evidence in your QA folder:
   - Sprites:
     `GODOT --headless --path . --script res://addons/gamekit/contact_sheet.gd -- --spec res://assets/specs/<id>.json --out <your QA folder> --name <KEY>-1-<id>`
   - A model (it needs a display, so without `--headless`):
     `GODOT --path . --script res://addons/gamekit/turntable.gd -- --model res://assets/models/<id>.glb --out <your QA folder> --name <KEY>-1-<id>`
   - Audio has no image. Give each file's path in the worktree and its
     length, and tell the user to open it.
3. Compare the evidence with the bible, the decisions and the spec's `brief`:
   - Sprites: look at the contact sheet. The same character in every frame,
     a readable silhouette at the game's scale, the loop's last frame
     leading into the first, the view and direction asked for.
   - A model: proportions and origin as the spec says, no faces missing from
     any of the four views, colours from the palette.
   - Audio: read the song source. Every track the same length, the key and
     tempo the decision file states, a loop whose last bar leads to the
     first, no track that sits silent. Say plainly that nobody has listened
     to it yet.
4. The record: the header table, one section per file with its evidence, a
   verdict table (item → pass / fail / not verifiable), and the problems
   P1..Pn, each with a suggestion the generating stage can act on.

**The verdict is about the spec and the bible, not about taste.** `pass`: the
asset is what the spec describes and breaks no bible entry or decision.
`fail`: each departure is a problem. Whether it looks or sounds good is the
user's call: never answer it for them.

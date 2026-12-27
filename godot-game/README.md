# Juegos con Godot

A workbench for developing a Godot 4 game with Tinto's Delivery: its
mechanics, its story, its sprites, its 3D models and its audio. Everything
is made on your machine, with no paid service: each kind of work ends as
files in the game's repository, checked by a command, with evidence you
judge in Tinto.

**Status: draft, 0.5.0.** The kit's scripts run on Godot 4.8 on Windows. No
Delivery task has used the workbench yet. The first task in a repository
(**Preparar el repositorio**) runs each script again and reports what fails.

It needs a Tinto newer than the 5.5.0 release: 5.5.0 and earlier do not know
local tools and show this mod as invalid.

## What you need

You can start from an empty folder: add it to Tinto as a project, which offers
to create it, and choose this workbench. The first task creates the Godot
project, the game bible and the kit. If the repository is not on GitHub, the
coordinator offers to create a private one, because Delivery publishes each
task there; that needs the `gh` command, signed in.

| For | You need |
|---|---|
| Everything | Godot 4.5 or later (`godot`, and `godot_console` on Windows), and a Tinto that supports local tools |
| Pixel art with animated characters | Aseprite as `aseprite` |
| 3D models | Blender as `blender` |

**Aseprite is compiled on your machine.** Its licence allows a personal build
but not sharing the program, so the workbench downloads the official source
and builds it, once: 10 to 40 minutes on Windows, with the Visual Studio C++
tools (it asks before installing those too). The result has no window: the
agents draw with it. To edit a sprite by hand you need a normal Aseprite,
which opens the same files. A game with only objects or small effects uses
text grids instead and needs none of this.

Tinto installs Godot and Blender for you. When one is missing, the coordinator proposes
the command that installs it (`winget` on Windows, `brew` on macOS) and
Tinto runs it once you approve. Jobs wait meanwhile instead of failing.

- On Windows, Blender's installer does not put `blender` on the `PATH`, and
  Godot's commands need developer mode or an administrator. The coordinator
  tells you which folder to add when that happens; restart Tinto afterwards.
- On Linux, install them with your distribution's package.

Optional: allow the **Godot** tool under **Ajustes del repositorio → Mod**.
It is a program that runs on your machine
([godot-mcp](https://github.com/Coding-Solo/godot-mcp), started with `npx`,
so it needs Node.js). With it, mechanics QA also runs the game and reads its
debug output. Without it, QA works from captures.

## How sprites and audio are made

The agent makes the source and the kit builds the file with Godot:

| Asset | Its source | Built by |
|---|---|---|
| A sprite sheet of a game with animated characters | an Aseprite file with layers, frames and tags (`assets/src/<name>.aseprite`) | `make_sprite.gd` → `.png` |
| A sprite sheet of any other game | a grid of characters, one per pixel, with its colours (`assets/src/<name>.sprite.txt`) | `make_sprite.gd` → `.png` |
| Music or a sound effect | tracks of notes played by square, triangle, saw, sine and noise waves (`assets/src/<name>.song.json`) | `make_audio.gd` → `.wav` |
| A 3D model | a Blender script (`assets/src/<id>.py`) | Blender → `.glb` |

The source is in the pull request, so a sprite or a tune is fixed and rebuilt
from it, and the same source always gives the same file. Text sources can be
read in the pull request; an Aseprite file is judged by its contact sheet.

What to expect: small pixel art (16 or 32 pixel frames, few colours) and
chiptune. A painted illustration, a recorded instrument or a voice is
beyond it; put files made elsewhere in the repository with a spec that says
`"tool": "hand"`.

## Kinds of work

| Tipo de trabajo | Stages | What you get |
|---|---|---|
| Preparar el repositorio | Implementación → Revisión | The Godot project when there is none, the game bible (`design/`), the kit (`addons/gamekit/`) and the checks |
| Planificar un hito | Implementación → Revisión | `design/plan.md`: one slice you can play, its tasks in order and what is cut |
| Mecánica | Pruebas → Implementación → Revisión → QA | Gameplay code with tests, captures of the scene running, and the command to play it yourself |
| Historia | Guion → Revisión de continuidad | Story files in the format your repository uses |
| Sprites | Sprites → Revisión del recurso | Sprite sheets, with a contact sheet to judge them |
| Modelo 3D | Modelo 3D → Revisión del recurso | A `.glb` built by a Blender script, with four views of it |
| Audio | Audio → Revisión del recurso | Music or sound effects. You open the file to listen: Tinto's record cannot play audio |

Start with **Preparar el repositorio**. It asks you for the game's pillars,
its art style and the tone of its story, and writes them into the bible that
every later task reads. Then **Planificar un hito** turns "a game about X"
into one playable slice and its tasks.

## Brainstorm by playing

In a repository with this workbench, Tinto's **Brainstorm** works as a game
table. You tell the agent an idea and it:

1. proposes three different games it could be;
2. builds small prototypes of the one you pick, all in one window: you press
   1, 2 or 3 to feel each version, and R to reload the numbers you change;
3. gets the machine ready for the art your game needs, asking before it
   installs anything, and proves it works;
4. shows the same scene in two or three looks, and themes to listen to;
5. cuts it down to one slice you can play.

**Generar propuestas** then writes the tasks with what you chose: the numbers,
the look and what you rejected. The first one prepares the repository, so
nobody asks you again. The prototypes are thrown away: Delivery builds the
real thing with tests.

The agent asks your permission to run Godot when its sandbox cannot.

## The game bible

Four files hold what the game is, so every task works from the same facts:
`design/game.md`, `design/narrative.md`, `design/art.md` and
`design/audio.md`, plus the palette in `design/palette.hex`. Each task adds
one file under `design/decisions/` with what it settled and what you
rejected on the way, so later tasks do not try it again.

## Limits

- Mechanics run on Delivery's built-in stages and keep Tinto's full
  autonomy. The other kinds of work run on this workbench's flows, where
  Tinto leaves recovery to the coordinator.
- QA captures and model views need Godot to open a window on the machine.
- The checks prove an asset matches its spec. Whether it looks or sounds
  right, and whether a mechanic feels right, is yours to decide.
- Image, model and audio files that were under `assets/` before the kit are
  listed in `assets/specs/without-spec.txt`. Any later one needs a spec, or
  the asset check fails.

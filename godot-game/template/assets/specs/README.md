# Asset specs

One JSON file per asset, named after its `id`. A spec is written before the
asset and says what the asset is, which files it consists of, what it must
satisfy and where it came from. An image, model or audio file under `assets/`
that no spec lists fails the check:

```
godot --headless --path . --script res://addons/gamekit/check_assets.gd
```

On Windows the command is `godot_console`: plain `godot` gives no exit code.
Files that were here before the kit may be listed in `without-spec.txt`, one
path per line; the check accepts those.

A sprite (`kit-sprite.json` is a working one):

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

A model replaces the last four fields with `"max_triangles": 800`. Audio
replaces them with `"seconds": [20, 40]` and `"loop": true`
(`kit-sound.json`).

`source.tool` says how the file is made:

| `tool` | The file is | Its source |
|---|---|---|
| `aseprite` | exported by `addons/gamekit/make_sprite.gd` | `assets/src/<file name>.aseprite` |
| `gamekit` | built by `addons/gamekit/make_sprite.gd` or `make_audio.gd` | `assets/src/<file name>.sprite.txt` or `.song.json` |
| `blender` | exported by a Blender script | `assets/src/<id>.py` |
| `hand` | made by a person, in any program | none |

A sprite with `aseprite` or `gamekit` must be exactly what its source describes: change
the source and build again, never the PNG.

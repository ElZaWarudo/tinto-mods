# Art

How the game looks. Every sprite and model task reads this file, then the
decisions in `design/decisions/art/`. `TBD` marks what nobody has decided
yet.

## Style

The look in a few sentences, in words an artist can follow: era, shading,
where the light comes from, outline, level of detail, references by
description (never by artist name).

TBD

## Sprites

One art pixel is one game pixel. Every sprite is drawn at the sizes below
and shown at a whole-number scale: never scaled, rotated or mixed with art
drawn at another density.

| | |
|---|---|
| Made with | TBD (Aseprite when characters are animated; text grids when there are only objects or small effects) |
| Base resolution and display scale | TBD (for example 480 x 270, shown x2 or x4) |
| Tile size | TBD (for example 16 x 16) |
| Character frame size | TBD (for example 32 x 32, body about 16 x 24) |
| Foot anchor (the row the feet rest on, and the column of the centre) | TBD |
| Small props, large props | TBD (one tile; multiples of a tile) |
| Effects and projectiles | TBD |
| View (side, top-down, isometric) | TBD |
| Directions drawn (which are mirrored) | TBD |
| Palette | `design/palette.hex` |
| Hard alpha (no partly transparent pixels) | TBD |

## 3D models

| | |
|---|---|
| Unit | 1 unit = 1 metre |
| Up and forward axes | TBD |
| Triangle budget: prop | TBD |
| Triangle budget: character | TBD |
| Materials | TBD |

## Settled and rejected

What planning tasks fold in from `design/decisions/art/`.

| What | Settled or rejected | Why |
|---|---|---|

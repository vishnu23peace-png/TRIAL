# Godot project

Pixel-perfect 2D starter targeting **Godot 4.7.x**.

There is no scene yet — this is the render configuration only, so that the
first sprite you drop in is already on the correct pixel grid instead of
needing a retrofit later.

## Open it

1. Install Godot 4.7 (standard build is fine; you don't need .NET unless you
   want C#).
2. Godot Project Manager → **Import** → select `godot/project.godot`.

## What's configured

| | |
|---|---|
| Native resolution | 384×216 (×5 = 1080p, ×10 = 4K) |
| Window opens at | 1536×864 (4× native) |
| Stretch | `viewport` + `integer` scaling |
| Texture filter | Nearest, no mipmaps, project-wide default |
| Pixel snapping | Transforms and vertices both snapped |
| Anti-aliasing | Off |

`shaders/pixelate.gdshader` is a post-process pixelation effect intended for
*transitions and effects*, not for the base game look — read the header comment
in the file before using it.

## First things to build

Get the feel right before anything else:

1. `CharacterBody2D` player — move, jump, coyote time, jump buffering.
2. One attack with hit-stop (~80 ms freeze on connect), screen shake, hit flash.
3. One enemy that can hurt you and be killed.
4. `TileMapLayer` with 16×16 tiles for a single test room.
5. `CanvasModulate` (dark base) + `PointLight2D` torches for the mood.

Only after that loop feels good is it worth adding progression, menus, or
content.

Background and rationale: [`../docs/engine-and-art-direction.md`](../docs/engine-and-art-direction.md)

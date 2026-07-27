# Engine & Art Direction — Decision Doc

Status: **draft / decision pending**
Date: 2026-07-27
Engine target: **Godot 4.7.1** (current stable, released 2026-07-13)

---

## 0. Where the project actually is

The repository currently contains a README and a Python `.gitignore`. There is
**no engine project, no code, and no assets committed**. So "is the current
approach good?" can only be answered against the *stated plan* — Godot + a
pixelated look modelled on three reference trailers — not against anything
built yet. That is a fine place to be; it just means every decision below is
still free and cheap to change.

---

## 1. The three references are NOT one art style

This is the single most important finding. The plan says "pixelated like the
references," but the references split into two incompatible pipelines.

### BATARA: Fate Unbound — *not pixel art*
2D **hand-painted** dark-fantasy Sekiro-like by Unfated Studios, Indonesian
mythological setting. What the frames actually show:

- High-resolution digitally painted backgrounds with heavy atmospheric
  perspective — the playable character is a tiny, high-contrast red silhouette
  against huge dim painted environments.
- Cinematic full-screen painted illustrations for cutscenes and character
  portraits, composited with animated "torn paper" frames and a red thread
  motif.
- Ornate vector-crisp dialogue UI (thin gold filigree frames, serif small-caps
  name plates) that would look wrong at pixel resolution.
- Combat framed as parry-timing set pieces, with full-screen prompt cards.

The team states the art is painted by hand with no AI assistance. **This look
is bought with artist-hours, not with engine features.** If this is the target,
pixelation is the wrong direction entirely.

### Undying Soul — *true low-res pixel art*
2D action roguelite platformer. Torch-lit stone dungeons and swampy caverns,
readable chunky sprites (characters read as roughly 32–48 px tall), floating
white damage numbers, red blood particle bursts, hard black vignette at the
screen edges. Warm point lights against a cool dark base — a classic 2D
lighting setup, not painted-in shading.

### Weather the Swarm — *pixel art, higher density, systems-heavy*
Sci-fi co-op run-and-gun roguelite by Italian studio Beatrate, targeting PC and
consoles in 2027. Same pixel grid family as Undying Soul but far busier:
saturated alien palettes (magenta rock, acid green sky), **fully destructible
tile terrain**, dozens of simultaneous entities, jetpack traversal, big additive
explosion flashes with bloom. Note that its *key art* (the Steam capsule shot at
the end of the trailer) is painted, not pixel — a common and worthwhile split:
pixel in-game, painted for marketing.

### What this means for you

| | BATARA | Undying Soul | Weather the Swarm |
|---|---|---|---|
| Pipeline | Painted high-res | Low-res pixel | Low-res pixel |
| Art cost per screen | Very high | Low–medium | Medium |
| Solo-feasible? | No, realistically | Yes | Yes, but systems-heavy |
| Engine matters? | Barely | Somewhat | A lot (destruction, entity count) |

**You have to pick one lane.** Blending painted backgrounds with pixel
characters is possible but it is the hardest of the three to make look
intentional — mismatched pixel density is the most common way an indie 2D game
reads as "amateur" even when every individual asset is good.

**Recommendation:** target the **Undying Soul lane** — a fixed low native
resolution, everything on one pixel grid — and steal BATARA's *lighting and
composition* (tiny bright character, huge dark environment, strong silhouette,
heavy vignette) rather than its rendering technique. That gets you most of the
mood at a fraction of the art cost. Save painted illustration for key art,
portraits, and the Steam page.

---

## 2. Is Godot the right engine here?

**Yes, for the pixel-art lane — with two real caveats.** Godot is arguably the
strongest engine available for 2D pixel games specifically.

### Genuine strong points

**1. 2D is a first-class renderer, not 3D with the Z axis ignored.**
Unity's 2D is sprites on quads in a 3D scene. Godot has a separate `CanvasItem`
rendering path with its own transform stack, its own lighting, and its own
material system. Practical consequences: no z-fighting weirdness, no
orthographic-camera fiddling, sane 2D coordinates in pixels.

**2. Pixel-perfect rendering is a project setting, not a plugin.**
The exact combination you need — low-res viewport, integer-only upscaling,
nearest-neighbour filtering, transform snapping — ships in the box:

```
display/window/stretch/mode        = "viewport"
display/window/stretch/scale_mode  = "integer"
rendering/textures/canvas_textures/default_texture_filter = 0   # Nearest
rendering/2d/snap/snap_2d_transforms_to_pixel = true
rendering/2d/snap/snap_2d_vertices_to_pixel   = true
```

In Unity this is a package plus a camera component plus manual care. Here it's
five lines, pre-wired in `godot/project.godot` in this repo.

**3. 2D lighting is exactly the Undying Soul toolkit.**
`PointLight2D` + `LightOccluder2D` (real 2D shadow casting) + `CanvasModulate`
(tint the whole scene dark) + normal maps on sprites via `CanvasTexture`. The
torch-lit-dungeon look is four nodes, not a shader you have to write.
`WorldEnvironment` glow gives you Weather the Swarm's explosion bloom, and
Godot 4.7 added HDR output on top of that.

**4. Tilemaps and destructible terrain.**
`TileMapLayer` (the 4.3+ replacement for `TileMap`) with terrain autotiling
handles level authoring. Because tiles are just cells in a data structure,
Weather the Swarm-style destruction is `set_cell()` calls plus a particle burst —
genuinely straightforward, unlike doing it against baked geometry.

**5. Animation tooling.** `AnimationPlayer` can key *any* property (including
custom script vars, shader uniforms, and node visibility), and `AnimationTree`
gives you a real state machine with blending for attack/dash/hurt chains.
Hit-stop, screen shake, and hit-flash — the "juice" layer that makes combat feel
good — are trivial to wire here.

**6. Iteration speed.** GDScript hot-reloads, the editor is a ~130 MB download
with no account, no seat licence, no revenue share, MIT-licensed. For a project
at commit #1 with an undecided design, that iteration loop matters more than
raw engine power.

### The two caveats — be honest about these

**Console porting.** All three of your references are console-bound. Godot has
no official console export; you go through a third party (W4 Games, Pineapple
Works, Lone Wolf) or port yourself under NDA. Unity and Unreal have first-party
console pipelines. If day-one Switch/PS5 is a hard requirement, price this in
now — it is a real cost and a real dependency. If you're PC/Steam-first (which
you should be for a first commercial title), it's a non-issue for a year+.

**Ecosystem depth.** Fewer off-the-shelf plugins, fewer paid assets, fewer
Stack Overflow answers than Unity. Mostly a non-problem for 2D, where you're
writing your own systems anyway — but it bites on things like analytics SDKs,
ad networks, and platform integrations.

**Not caveats, despite the internet:** 2D performance (fine — Godot handles
thousands of sprites), and 3D quality (irrelevant to you).

**Verdict: Godot is the right call for the pixel lane.** It would also be
adequate for the BATARA lane, but there the engine is nearly irrelevant — that
project lives or dies on having a painter.

---

## 3. Can we make the characters pixelated? Three ways, and only one is right

Yes. But "pixelated" means three different techniques with very different
outcomes, and picking wrong is the classic mistake.

### Method A — Authentic pixel art (recommended)
Draw sprites small (character ~32–48 px tall), set the game's native viewport to
something like **384×216** or **480×270** (both scale to 1080p and 4K by whole
numbers), and let Godot integer-upscale the whole frame.

- Every pixel on screen is the same size. Nothing shimmers.
- Cheap to render, cheap to iterate.
- Cost: you need someone who can animate pixel art. Non-negotiable.
- This is what Undying Soul and Weather the Swarm do.

### Method B — Post-process pixelation shader
Render normally at high resolution, then downsample in a full-screen shader.
`godot/shaders/pixelate.gdshader` in this repo does exactly this, with optional
colour quantisation.

- Useful as a **stylistic effect** (a flashback, a death transition, a glitch
  hit) or to prototype the look before committing to real sprite work.
- Bad as a whole-game solution: anti-aliased source art produces mushy blocks,
  rotated and scaled objects don't respect the grid, and the camera crawls
  produce crawling artifacts. It reads as "photo with a mosaic filter," not as
  pixel art.

### Method C — 3D rendered into a low-res viewport ("pixel-3D")
Put a 3D character in a `SubViewport` sized 384×216 with nearest filtering, then
display that viewport as a texture in the 2D scene.

- Real win: you get every animation and every facing angle from one rigged
  model, instead of hand-drawing eight directions × twelve animations.
- Real cost: it looks subtly *wrong* to pixel-art-literate players unless you
  snap the model's world position to the pixel grid, lock animation to a low
  sample rate (8–12 fps), and hand-authored a limited palette. Getting it to
  pass is more work than people expect.
- Worth considering only if you have 3D skills but not pixel-animation skills.

### The failure mode that kills indie pixel games

**Mixed pixel density.** Native-res sprites next to a high-res UI font next to a
particle effect drawn at 4× — each individually fine, together it reads as
broken. Rule: pick one native resolution, and *everything* — sprites, tiles,
fonts, particles, damage numbers, UI — is authored at that grid.

**The one deliberate exception:** BATARA-style ornate UI and painted portraits
can live outside the pixel grid *if* they're clearly a separate presentational
layer (full-screen cutscene, dialogue overlay) rather than mixed into the
gameplay frame. Undying Soul does this — pixel gameplay, cleaner UI numerals.

**Camera subpixel jitter.** A smoothly-lerped camera at a non-integer position
makes the whole world crawl. Snap the camera's final position to whole pixels,
or use `subpixel_position` on the viewport to smooth it correctly.

---

## 4. Recommended starting configuration

| Setting | Value | Why |
|---|---|---|
| Native resolution | **384×216** | ×5 = 1920×1080, ×10 = 4K. Clean integers. |
| Character height | 32–48 px | Matches Undying Soul's readability. |
| Tile size | 16×16 px | Standard; 24×13.5 tiles on screen. |
| Stretch mode | `viewport` | Renders the world at native res, then upscales. |
| Scale mode | `integer` | No blurry half-pixels. Black bars over stretching. |
| Texture filter | `Nearest` | Hard pixel edges. |
| Palette | 32–48 colours, locked | Enforces cohesion; cheap discipline. |
| Renderer | Forward+ (desktop) | Needed for 2D glow/HDR. Use Mobile if you port. |
| Animation fps | 8–12 | Higher rates fight the pixel aesthetic. |

Mood targets, borrowed from the references: dark desaturated base
(`CanvasModulate` around `#2a2438`), warm `PointLight2D` sources, bright
saturated player silhouette, heavy vignette, white damage numerals,
short punchy hit-stop (~80 ms) on every connect.

---

## 5. What to decide next

1. **Which lane** — pixel (Undying Soul) or painted (BATARA)? Everything else
   depends on this. Recommendation: pixel.
2. **Genre** — the references are three different games: a parry-focused
   souls-like, a roguelite platformer, and a co-op run-and-gun. Pick one core
   verb.
3. **Who makes the art?** This is the actual bottleneck, not the engine. If
   there's no pixel artist, that changes the recommendation (Method C, or a
   bought base pack + heavy recolouring for the prototype).
4. **PC-only or consoles?** Only this can invalidate the Godot choice.

Once (1) and (2) are locked, the next artifact is a playable feel prototype:
move, jump, attack, one enemy, full juice layer. Nothing else until that feels
good.

---

## Sources

- [BATARA: FATE UNBOUND — Kickstarter](https://www.kickstarter.com/projects/batara-fate-unbound/batara-fate-unbound-a-2d-indonesian-inspired-souls-like)
- [BATARA: FATE UNBOUND — Steam](https://store.steampowered.com/app/3941680/BATARA_FATE_UNBOUND/)
- [Weather the Swarm — Steam](https://store.steampowered.com/app/3918920/Weather_the_Swarm/)
- [Weather the Swarm — GamingOnLinux coverage](https://www.gamingonlinux.com/2026/07/weather-the-swarm-is-a-fun-looking-co-op-action-roguelite-with-destructible-terrain/)
- [Undying Soul — Announcement Trailer](https://www.youtube.com/watch?v=AcNpWYk6hzo)
- [Godot Engine — download archive / release history](https://godotengine.org/download/archive/)

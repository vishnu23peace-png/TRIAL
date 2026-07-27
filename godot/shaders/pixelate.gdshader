// Post-process pixelation + optional colour quantisation.
//
// WHAT THIS IS FOR
// ----------------
// This is Method B from docs/engine-and-art-direction.md. It fakes a pixel
// look by downsampling whatever is already on screen.
//
// Good uses:  a flashback or dream sequence, a death/defeat transition, a
//             "corruption" or glitch effect, a damage hit-frame, or quickly
//             previewing how a low native resolution reads before committing
//             to real pixel-art assets.
//
// Bad use:    the whole game. Anti-aliased source art turns to mush, rotated
//             and scaled objects ignore the grid, and a moving camera makes
//             the blocks crawl. For the real thing, author sprites at native
//             resolution and let project.godot do the work — no shader needed.
//
// USAGE
// -----
// Add a full-screen ColorRect above everything (anchors: Full Rect), assign a
// ShaderMaterial using this shader, and animate `target_resolution` down from
// the native size to blocky for a nice dissolve-into-pixels transition.

shader_type canvas_item;

// Sampled with nearest filtering so the block we pick is a single hard colour.
uniform sampler2D screen_tex : hint_screen_texture, filter_nearest;

// The virtual resolution to snap to. Lower = chunkier.
// Set to the project's native 384x216 for a no-op; try 96x54 for heavy blocks.
uniform vec2 target_resolution = vec2(96.0, 54.0);

// Colour depth per channel. 0 disables quantisation.
// 4-6 gives a convincingly limited retro palette.
uniform int color_steps : hint_range(0, 32) = 0;

// Blend between the untouched screen (0.0) and the full effect (1.0).
// Animate this for a fade-in rather than a hard cut.
uniform float amount : hint_range(0.0, 1.0) = 1.0;

void fragment() {
	// Snap the UV to the centre of its virtual pixel. Sampling the centre
	// rather than the corner avoids picking up the neighbouring block's colour.
	vec2 block_uv = (floor(SCREEN_UV * target_resolution) + 0.5) / target_resolution;

	vec3 pixelated = texture(screen_tex, block_uv).rgb;

	if (color_steps > 0) {
		float steps = float(color_steps);
		// floor() to the step below, then rescale so the brightest step still
		// reaches 1.0 — otherwise whites go grey.
		pixelated = floor(pixelated * steps) / max(steps - 1.0, 1.0);
		pixelated = clamp(pixelated, 0.0, 1.0);
	}

	vec3 original = texture(screen_tex, SCREEN_UV).rgb;
	COLOR = vec4(mix(original, pixelated, amount), 1.0);
}

#ifndef HSN_WAVE_GLSL
#define HSN_WAVE_GLSL
#include "/lib/settings.glsl"

// Sway foliage in stable world space. The phase comes from the block center
// (at_midBlock) and the amount scales from the anchored base to the tip, so a
// plant bends instead of sliding across the ground and movement does not change
// the wave speed.
vec3 waveFoliage(vec3 world, vec3 midBlock, float entityId, float time) {
#ifdef WAVING_FOLIAGE
	if (WAVING_STRENGTH <= 0.0) return world;
	float t = time * WAVING_SPEED;
	float amp = WAVING_STRENGTH;

	vec3 center = world + midBlock / 64.0;
	float height = clamp(0.5 - midBlock.y / 64.0, 0.0, 1.0);

	if (entityId == 10000.0) {
		world.x += sin(t * 1.7 + center.z * 0.85 + center.x * 0.15) * amp * height;
		world.z += cos(t * 1.3 + center.x * 0.70 + center.z * 0.12) * amp * 0.75 * height;
		world.y += sin(t * 2.1 + center.x + center.z) * amp * 0.15 * height;
	} else if (entityId == 10002.0) {
		world.x += sin(t * 1.15 + center.z * 0.45 + center.x * 0.08) * amp * 0.45 * height;
		world.z += cos(t * 0.95 + center.x * 0.40 + center.z * 0.07) * amp * 0.35 * height;
	}
	// Vines and hanging plants stay still (no 10001 swing).
#endif
	return world;
}
#endif

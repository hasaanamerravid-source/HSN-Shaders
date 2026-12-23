#ifndef HSN_BLOOM_GLSL
#define HSN_BLOOM_GLSL

// Five-tap separable blur used by the horizontal and vertical bloom passes.
// Weights sum to 1.0, so the blur only spreads light and does not add energy.
vec3 hsnBlur5(sampler2D tex, vec2 uv, vec2 step) {
	vec3 acc = texture(tex, uv).rgb * 0.294;
	acc += texture(tex, uv + step * 1.45).rgb * 0.250;
	acc += texture(tex, uv - step * 1.45).rgb * 0.250;
	acc += texture(tex, uv + step * 3.20).rgb * 0.103;
	acc += texture(tex, uv - step * 3.20).rgb * 0.103;
	return acc;
}

#endif

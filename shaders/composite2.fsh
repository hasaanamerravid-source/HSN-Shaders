#version 330 compatibility

uniform sampler2D colortex0;
uniform sampler2D colortex2;
uniform float viewHeight;

in vec2 texcoord;

#include "/lib/settings.glsl"
#include "/lib/bloom.glsl"

/* RENDERTARGETS: 0 */
layout(location = 0) out vec4 color;

void main() {
	color = texture(colortex0, texcoord);
#ifdef BLOOM_ENABLED
	// Vertical blur of the horizontal pass, then add it to the scene.
	vec3 acc = hsnBlur5(colortex2, texcoord, vec2(0.0, 1.0 / viewHeight));
	color.rgb += acc * (0.30 + BLOOM_STRENGTH * 0.45 + GLOW_STRENGTH * 0.20);
#endif
}

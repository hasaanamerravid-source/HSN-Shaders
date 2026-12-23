#version 330 compatibility

uniform sampler2D colortex1;
uniform float viewWidth;

in vec2 texcoord;

#include "/lib/settings.glsl"
#include "/lib/bloom.glsl"

/* RENDERTARGETS: 2 */
layout(location = 0) out vec4 bloom;

void main() {
#ifdef BLOOM_ENABLED
	// Read colortex1 and write colortex2 so the blur never reads its own output.
	bloom = vec4(hsnBlur5(colortex1, texcoord, vec2(1.0 / viewWidth, 0.0)), 1.0);
#else
	bloom = texture(colortex1, texcoord);
#endif
}

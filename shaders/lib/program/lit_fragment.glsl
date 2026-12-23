uniform sampler2D lightmap;
uniform sampler2D gtexture;
uniform vec3 shadowLightPosition;
uniform vec3 sunPosition;
uniform mat4 gbufferModelView;
uniform float alphaTestRef = 0.1;

in vec2 lmcoord;
in vec2 texcoord;
in vec4 glcolor;
in vec3 normal;
in vec4 shadowPos;
in float hsnMat;

#include "/lib/common.glsl"
#include "/lib/lighting.glsl"

/* RENDERTARGETS: 0 */
layout(location = 0) out vec4 color;

// Shared fragment stage for non-entity lit geometry. Entities use their own
// fragment stage because they also apply entityColor.
void main() {
	color = texture(gtexture, texcoord) * glcolor;
	vec3 up = normalize(gbufferModelView[1].xyz);
	color.rgb = hsnLight(color.rgb, lmcoord, normal, shadowPos, shadowLightPosition, sunPosition, up, hsnMat);
	if (color.a < alphaTestRef) discard;
}

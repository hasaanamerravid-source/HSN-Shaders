uniform sampler2D lightmap;
uniform sampler2D gtexture;
uniform sampler2D watertex;
uniform sampler2D noisetex;
uniform vec3 shadowLightPosition;
uniform vec3 sunPosition;
uniform mat4 gbufferModelView;
uniform float frameTimeCounter;
uniform float alphaTestRef = 0.1;

in vec2 lmcoord;
in vec2 texcoord;
in vec4 glcolor;
in vec3 viewPos;
in vec3 normal;
in vec4 shadowPos;
in float hsnMat;

#include "/lib/settings.glsl"
#include "/lib/lighting.glsl"

/* RENDERTARGETS: 0 */
layout(location = 0) out vec4 color;

// Shared fragment stage for water and other translucent terrain.
void main() {
	color = texture(gtexture, texcoord) * glcolor;
	vec3 up = normalize(gbufferModelView[1].xyz);
	float waterMask = float(hsnMat > 10199.5 && hsnMat < 10200.5);
	vec3 n = normalize(mix(normal, up, waterMask));
	color.rgb = hsnLight(color.rgb, lmcoord, n, shadowPos, shadowLightPosition, sunPosition, up, hsnMat);

	// Water-only tint and ripples. Both are off by default, so the default look
	// stays close to vanilla and other translucent blocks are never tinted.
	if (waterMask > 0.5) {
#ifdef WATER_WAVES
		if (WATER_WAVE_STRENGTH > 0.001) {
			vec2 ripple = texture(watertex, texcoord * 2.5 + vec2(frameTimeCounter * 0.03, frameTimeCounter * 0.02)).rg;
			vec2 noise = texture(noisetex, texcoord * 1.4 - vec2(frameTimeCounter * 0.015, 0.0)).rg;
			float rippleMix = (ripple.x + noise.x) * 0.5;
			color.rgb *= mix(vec3(1.0), vec3(0.92, 1.04, 1.08), rippleMix * WATER_WAVE_STRENGTH);
		}
#endif

		if (WATER_TINT > 0.001) {
			vec3 look = normalize(-viewPos);
			float fresnel = pow(1.0 - clamp(look.y * 0.5 + 0.5, 0.0, 1.0), 2.0);
			vec3 teal = vec3(0.30, 0.62, 0.74);
			vec3 rim = vec3(0.95, 0.70, 0.36);
			vec3 tint = mix(teal, rim, fresnel * 0.4);
			color.rgb = mix(color.rgb, color.rgb * tint * 1.25, WATER_TINT);
			color.a = mix(color.a, min(color.a + 0.10, 0.90), WATER_TINT * 0.5);
		}
	}

	if (color.a < alphaTestRef) discard;
}

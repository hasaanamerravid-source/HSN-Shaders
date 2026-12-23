in vec4 mc_Entity;
in vec4 at_midBlock;

uniform mat4 gbufferModelView;
uniform mat4 gbufferModelViewInverse;
uniform mat4 shadowModelView;
uniform mat4 shadowProjection;
uniform vec3 shadowLightPosition;
uniform vec3 cameraPosition;
uniform float frameTimeCounter;

out vec2 lmcoord;
out vec2 texcoord;
out vec4 glcolor;
out vec3 normal;
out vec4 shadowPos;
out float hsnFoliage;
out float hsnMat;

#include "/lib/distort.glsl"
#include "/lib/wave.glsl"

// Shared vertex stage for all terrain programs. Keeping one copy means waving,
// shadow coordinates and material IDs stay in sync across solid, cutout and the
// legacy terrain_* aliases.
void main() {
	texcoord = (gl_TextureMatrix[0] * gl_MultiTexCoord0).xy;
	lmcoord = (gl_TextureMatrix[1] * gl_MultiTexCoord1).xy;
	glcolor = gl_Color;
	normal = normalize(gl_NormalMatrix * gl_Normal);
	hsnFoliage = float(mc_Entity.x == 10000.0);
	hsnMat = mc_Entity.x;

	vec4 viewPos = gl_ModelViewMatrix * gl_Vertex;
	vec4 playerPos = gbufferModelViewInverse * viewPos;

	// Wave in stable world space, anchored to the block using at_midBlock.
	vec3 worldPos = playerPos.xyz + cameraPosition;
	vec3 wavedWorld = waveFoliage(worldPos, at_midBlock.xyz, mc_Entity.x, frameTimeCounter);
	playerPos.xyz = wavedWorld - cameraPosition;
	viewPos = gbufferModelView * playerPos;

	float lightDot = dot(normalize(shadowLightPosition), normal);
#ifdef EXCLUDE_FOLIAGE
	if (mc_Entity.x == 10000.0) lightDot = 1.0;
#endif

	shadowPos = hsnShadowCoord(playerPos, max(lightDot, 0.08));
	shadowPos.w = lightDot;
	gl_Position = gl_ProjectionMatrix * viewPos;
}

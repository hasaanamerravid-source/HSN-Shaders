in vec4 mc_Entity;

uniform mat4 gbufferModelView;
uniform mat4 gbufferModelViewInverse;
uniform mat4 shadowModelView;
uniform mat4 shadowProjection;
uniform vec3 shadowLightPosition;

out vec2 lmcoord;
out vec2 texcoord;
out vec4 glcolor;
out vec3 viewPos;
out vec3 normal;
out vec4 shadowPos;
out float hsnMat;

#include "/lib/distort.glsl"

// Shared vertex stage for water and other translucent terrain.
void main() {
	texcoord = (gl_TextureMatrix[0] * gl_MultiTexCoord0).xy;
	lmcoord = (gl_TextureMatrix[1] * gl_MultiTexCoord1).xy;
	glcolor = gl_Color;
	hsnMat = mc_Entity.x;
	normal = normalize(gl_NormalMatrix * gl_Normal);

	vec4 vp = gl_ModelViewMatrix * gl_Vertex;
	viewPos = vp.xyz;
	vec4 playerPos = gbufferModelViewInverse * vp;

	// Water faces up. Glass, ice and portals keep their real normal. Use view
	// space up so the water lighting does not change when the camera turns.
	vec3 upView = normalize(gbufferModelView[1].xyz);
	float waterMask = float(hsnMat > 10199.5 && hsnMat < 10200.5);
	vec3 lightNormal = normalize(mix(normal, upView, waterMask));
	float lightDot = max(dot(normalize(shadowLightPosition), lightNormal), mix(0.08, 0.15, waterMask));
	shadowPos = hsnShadowCoord(playerPos, lightDot);
	shadowPos.w = lightDot;
	gl_Position = gl_ProjectionMatrix * vp;
}

out vec2 texcoord;
out vec4 glcolor;

// Shared vertex stage for unlit textured geometry (beacon beam, spider eyes,
// clouds).
void main() {
	gl_Position = ftransform();
	texcoord = (gl_TextureMatrix[0] * gl_MultiTexCoord0).xy;
	glcolor = gl_Color;
}

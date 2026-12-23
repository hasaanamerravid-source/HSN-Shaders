#ifndef HSN_SETTINGS_GLSL
#define HSN_SETTINGS_GLSL

// HSN-Shaders Lite 26.4.1 settings.
// Float options listed in realtime.properties update live on Iris 1.12.3+.
// Options checked with #if / #ifdef still require a shader reload.

#ifndef SHADOW_QUALITY
#define SHADOW_QUALITY 1 // [-1 0 1]
#endif
#ifndef SHADOW_BRIGHTNESS
#define SHADOW_BRIGHTNESS 0.64 // [0.50 0.58 0.64 0.68 0.72 0.75 0.82 0.88 0.94]
#endif
#ifndef SHADOW_DISTORT_FACTOR
#define SHADOW_DISTORT_FACTOR 0.22 // [0.12 0.18 0.22 0.28 0.35]
#endif
#ifndef SHADOW_BIAS
#define SHADOW_BIAS 1.00 // [0.50 1.00 1.50 2.00 2.50 3.50 5.00]
#endif
#ifndef SHADOW_SOFTNESS
#define SHADOW_SOFTNESS 2.80 // [1.50 2.00 2.80 3.60 4.50]
#endif
#define EXCLUDE_FOLIAGE

const int shadowMapResolution = 1024; // [512 1024 2048]
const float shadowDistance = 160.0; // [64.0 80.0 96.0 128.0 160.0 192.0 256.0]
const float shadowIntervalSize = 4.0;
const bool shadowHardwareFiltering = false;
const float sunPathRotation = -30.0;

#ifndef WARMTH
#define WARMTH 0.35 // [0.00 0.15 0.35 0.38 0.45 0.55 0.80 1.00]
#endif
#ifndef SATURATION
#define SATURATION 1.08 // [0.80 0.90 1.00 1.05 1.08 1.10 1.12 1.20 1.32]
#endif
#ifndef CONTRAST
#define CONTRAST 1.00 // [0.90 1.00 1.02 1.04 1.08 1.16]
#endif
#ifndef EXPOSURE
#define EXPOSURE 1.00 // [0.80 0.90 1.00 1.05 1.12 1.20 1.35]
#endif
#ifndef GLOW_STRENGTH
#define GLOW_STRENGTH 0.06 // [0.00 0.06 0.12 0.18 0.28]
#endif
#define POST_PROCESSING
#define BLOOM_ENABLED
#ifndef BLOOM_STRENGTH
#define BLOOM_STRENGTH 0.12 // [0.00 0.06 0.10 0.12 0.16 0.20 0.24 0.30 0.40]
#endif
#ifndef VIGNETTE
#define VIGNETTE 0.16 // [0.00 0.14 0.15 0.18 0.22 0.24 0.32 0.38 0.50]
#endif
#ifndef CHROMA_ABERRATION
#define CHROMA_ABERRATION 0.00 // [0.00 0.06 0.08 0.12 0.20]
#endif
#ifndef SHARPEN
#define SHARPEN 0.06 // [0.00 0.06 0.10 0.12 0.22 0.32]
#endif
#ifndef WATER_TINT
#define WATER_TINT 0.00 // [0.00 0.20 0.35 0.55 0.70 0.90]
#endif
// Off by default so water keeps the vanilla look. Enable in Water settings.
//#define WATER_WAVES
#ifndef WATER_WAVE_STRENGTH
#define WATER_WAVE_STRENGTH 0.35 // [0.00 0.15 0.25 0.35 0.50 0.70 1.00]
#endif
#ifndef WATER_FOG_DENSITY
#define WATER_FOG_DENSITY 0.045 // [0.020 0.030 0.045 0.060 0.080 0.120]
#endif
#ifndef FOG_STRENGTH
#define FOG_STRENGTH 1.15 // [0.00 0.50 0.75 1.00 1.15 1.20 1.35 1.60]
#endif
#ifndef NIGHT_FOG
#define NIGHT_FOG 1.00 // [0.00 0.50 0.75 1.00 1.35 1.70]
#endif
#ifndef FOG_DENSITY
#define FOG_DENSITY 1.10 // [0.35 0.60 1.00 1.15 1.40 1.80]
#endif
#define WAVING_FOLIAGE
#ifndef WAVING_SPEED
#define WAVING_SPEED 1.00 // [0.35 0.70 1.00 1.40 1.80]
#endif
#ifndef WAVING_STRENGTH
#define WAVING_STRENGTH 0.08 // [0.00 0.04 0.08 0.12 0.18]
#endif

// Experimental, off by default. Toggle them in the Experimental screen.
//#define SSAO_ENABLED
//#define GODRAYS_ENABLED
#ifndef SSAO_STRENGTH
#define SSAO_STRENGTH 0.55 // [0.25 0.40 0.55 0.70 0.90]
#endif
#ifndef GODRAYS_STRENGTH
#define GODRAYS_STRENGTH 0.35 // [0.15 0.25 0.35 0.50 0.70]
#endif

#endif

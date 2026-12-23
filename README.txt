HSN-Shaders Lite
A lightweight shader pack for Minecraft 26.4.1

HSN-Shaders is a performance-focused shader pack for Iris and Sodium. It adds
subtle visual enhancements while staying lightweight enough for a wide range of
hardware.

Built for Minecraft 26.4.1 with Iris 1.12.5+ and Sodium 0.9.4+. Iris 1.12.5
supports shader packs on both the Vulkan and OpenGL backends. For the most
stable experience on Windows with an AMD GPU, Iris recommends OpenGL.

Features
- Performance profiles: Potato, Low, Medium, and High
- Configurable soft and hard shadows with distance, softness, bias, brightness,
  and warp controls
- Bloom and highlight glow on bright sources (torches, lanterns, lava, portals,
  soul fire, the sun, and the moon)
- Post-processing controls: bloom, vignette, sharpen, chromatic aberration,
  exposure, warmth, saturation, and contrast
- Atmosphere: daytime and nighttime fog with density and strength controls;
  rain-aware sky; night grading that stays active when fog is off
- Water: optional surface ripples and tint, plus an underwater fog density control
- Foliage: anchored waving for grass, flowers, crops, and leaves; vines stay still
- Live tuning: exposure, color, bloom, fog, shadow softness, and water options
  update without reloading the pack on Iris 1.12.3+ (other options reload)
- Experimental options (off by default): screen-space ambient occlusion (SSAO)
  and god rays

Profiles
- Potato: maximum performance. Soft shadows, no bloom, no fog, no waving plants
- Low: light enhancements. Soft shadows, modest bloom and fog
- Medium: balanced look. Soft shadows, bloom, fog, and color grading (default)
- High: extended quality. Longer shadow distance, softer shadows, and stronger
  bloom while keeping the same overall style

Compatibility
- Minecraft 26.4.1 (26.4.x)
- Iris 1.12.5+ with Sodium 0.9.4+
- Vulkan or OpenGL graphics backend
- OptiFine is not available for Minecraft 26.4 as of December 2026, so use Iris

Installation
1. Install Fabric or NeoForge, Sodium 0.9.4+, and Iris 1.12.5+ for Minecraft
   26.4.1.
2. Put HSN-Shaders-26.4.1.zip directly in your .minecraft/shaderpacks folder.
   Do not unzip it.
3. Start the game and open Options > Video Settings > Shader Packs.
4. Select HSN-Shaders and select Apply.

If the pack looks wrong or the game crashes on Vulkan, set Graphics API to
Prefer OpenGL, fully restart the game, and select the pack again. This is the
current Iris recommendation on Windows with AMD GPUs.

Configuration
Open the shader settings screen in-game to pick a profile or change individual
settings. Profiles can be adjusted further. Experimental features have their own
screen and are off by default.

Lighting
Lighting is adapted from Miniature Shader by Mateus A. Kreuch (MIT License):
https://github.com/mateuskreuch/minecraft-miniature-shader

License
Released under the MIT License. See LICENSE.txt for the full text.

Support and feedback
Open an issue at https://github.com/hasaanamerravid-source/HSN-Shaders.

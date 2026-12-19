ofx3DGS
=====================================

A 3D Gaussian Splatting renderer addon for openFrameworks.

Introduction
-------------
ofx3DGS renders [3D Gaussian Splatting](https://repo-sam.inria.fr/fungraph/3d-gaussian-splatting/) scenes from standard PLY files (e.g. Postshot or SuperSplat exports) in openFrameworks.
It is designed for large scenes: on Windows and Linux, culling, projection and depth sorting run on the GPU every frame, so scenes with millions of splats (tested up to 16 million) render smoothly while the camera moves.
You can create a splat from a video following the writeup by Alex Carlier [here](https://www.reshot.ai/3d-gaussian-splatting).

Features
-------------
### Rendering
- **GPU pipeline (Windows / Linux, OpenGL 4.3)**: every frame, a compute pass culls and projects the visible splats, a 4-pass 8-bit radix sort orders them by depth, and `glDrawArraysIndirect` draws them. Nothing is read back to the CPU.
- **macOS fallback (OpenGL 4.1)**: the depth sort runs on a CPU worker thread when the camera changes, and the projection runs in the vertex shader.
- **Compact GPU data**: ~160 bytes per splat (geometry as float, SH as half float), drawn with instancing.
- Spherical harmonics up to degree 3, with view-dependent color.
- Standard 0.3 px² low-pass filter, with opacity compensation for data trained with anti-aliasing (detected automatically).
- Optional Y flip to convert from COLMAP (Y-down) to openFrameworks (Y-up).

### Loading
- Validates the PLY header and reports unsupported files instead of crashing.
- Optional limit on the number of splats and an opacity threshold; data beyond GPU limits is thinned out automatically.
- CPU-side data is released after upload.

### Look
- Color grading: tint, brightness, contrast, saturation, temperature, opacity scale
- Background color (composited behind the splats)
- Splat size scale (soft / blurry look) and max splat size (hides large floaters)
- Reverse sort (shows the back side, usable as an effect)
- Automatic camera fitting to the data, and rendering with any `ofCamera`

Requirements
------------
- openFrameworks **0.12.1** (tested on Windows / Visual Studio 2022)
- C++17
- OpenGL **4.3** on Windows / Linux (compute shaders), **4.1** on macOS (CPU sort fallback). Tested on NVIDIA RTX 5080.
  The path is chosen with `TARGET_WIN32` / `TARGET_LINUX` / `TARGET_OSX`; define `OFX3DGS_USE_COMPUTE` (1 or 0) before including `ofx3DGS.h` to override.
- The example uses [ofxImGui](https://github.com/jvcleave/ofxImGui), which is **not included** in this repository. Install it separately.

Installation
------------
1. Put this folder into `openFrameworks/addons/` as `ofx3DGS`.
2. Create or update your project with the projectGenerator, adding **ofx3DGS**. For the example, download [ofxImGui](https://github.com/jvcleave/ofxImGui) into `openFrameworks/addons/` and add it as well.
3. The shaders are loaded from `addons/ofx3DGS/shaders/`. The path is relative to `bin/data` and assumes your project is three levels below the openFrameworks root (e.g. `apps/myApps/myApp`). If your project lives elsewhere, edit `kShaderPath` in `src/ofx3DGS.cpp`.

### Visual Studio notes
- Set **C++ Language Standard** to `ISO C++17` (`/std:c++17`).
- If you get `'filesystem': a symbol with this name already exists`, add `/Zc:__cplusplus` to **C/C++ → Command Line → Additional Options**.

Use
------------
```cpp
// ofApp.h
#include "ofx3DGS.h"
ofx3DGS splat;

// ofApp.cpp
void ofApp::setup() {
	splat.fitDistance = 1.0f;                 // camera distance relative to the data radius
	splat.setup("pointcloud.ply", 0, 0.0f);   // file in bin/data, max splats (0 = all), min opacity
}

void ofApp::update() {
	splat.update();
}

void ofApp::draw() {
	splat.draw();   // clears the screen; draw your UI after this
}
```

`main.cpp` must create an OpenGL 4.3 context (4.1 on macOS):
```cpp
ofGLWindowSettings settings;
#ifdef TARGET_OSX
settings.setGLVersion(4, 1);
#else
settings.setGLVersion(4, 3);
#endif
settings.setSize(1920, 1080);
auto window = ofCreateWindow(settings);
ofRunApp(window, std::make_shared<ofApp>());
ofRunMainLoop();
```

### Parameters
All parameters are public members and can be changed at any time.

| Member | Default | Description |
|---|---|---|
| `fitDistance` | `1.5` | Camera distance relative to the data radius (set before `setup()`) |
| `flipY` | `true` | Rotate 180° around X (COLMAP Y-down → OF Y-up) |
| `bgColor` | `(60, 60, 60)` | Background color |
| `tint` | white | Color multiplier |
| `brightness` | `0` | Brightness offset |
| `contrast` | `1` | Contrast |
| `saturation` | `1` | Saturation (0 = grayscale) |
| `temperature` | `0` | Color temperature (-0.5 cool … 0.5 warm) |
| `alphaScale` | `1` | Opacity multiplier |
| `splatScale` | `1` | Splat size multiplier (>1 = softer) |
| `maxSplatSize` | `0` | Hide splats larger than this fraction of the scene radius (0 = off) |
| `antiAliased` | auto | Opacity compensation for anti-aliased training data |
| `reverseSort` | `false` | Draw far-to-near (shows the back side) |
| `cam` | | The built-in orbit camera (`ofEasyCam`); use `setCamera()` to render with another `ofCamera` |

Supported PLY format
------------
Standard 3D Gaussian Splatting PLY (binary little endian) with:
`x y z`, `f_dc_0..2`, `opacity` (or `opacity_linear`), `scale_0..2`, `rot_0..3`, and optionally `f_rest_*` (SH degree 0–3).
Anti-aliased data is detected from the header comments `anti_aliasing=1` (Postshot) and `SplatRenderMode: mip`.
Files exported from Postshot and SuperSplat (uncompressed) work. Compressed PLY formats are not supported.

Example
------------
`example/` is a viewer with an ImGui panel (requires [ofxImGui](https://github.com/jvcleave/ofxImGui), not included):
- **Load PLY...** button, `o` key, or drag & drop a `.ply` file (nothing is loaded at startup)
- Color grading, background, splat scale, max splat size, flip Y, reverse sort
- Camera modes (`c` key): orbit, and walk (WASD / QE, Shift faster, left drag to look); adjustable FOV and walk speed
- Settings are saved to `bin/data/settings.json` (`s` key, orbit mode only)
- `g` toggles the GUI

Known limitations
------------
- macOS path: the depth sort runs on the CPU, so the order can lag behind the camera when it moves quickly, and up to 16,777,216 splats are supported (splat indices are passed as float).
- On Windows with a non-UTF-8 system locale (e.g. Japanese), file and folder names with characters outside the system code page cannot be opened. Use ASCII names.

Compatibility
------------
openFrameworks 0.12.1

Credit
------------
ofx3DGS started from [ofxSplat](https://github.com/CharStiles/ofxSplat) by [Char Stiles](https://github.com/CharStiles) and Zach Lieberman, developed at the [Future Sketches Group](https://www.media.mit.edu/groups/future-sketches/overview/) at the [MIT Media Lab](https://www.media.mit.edu/).
Some parts are carried over from ofxSplat, such as the PLY loading and the basic structure of the shaders; the renderer has been largely rewritten. Thanks to both authors for the original work.

Based on [antimatter15/splat](https://github.com/antimatter15/splat).

License
-------
[MIT License](https://en.wikipedia.org/wiki/MIT_License). See `LICENSE`.

# All variables and this file are optional, if they are not present the PG and the
# makefiles will try to parse the correct values from the file system.
#
# Variables that specify exclusions can use % as a wildcard to specify that anything in
# that position will match. A partial path can also be specified to, for example, exclude
# a whole folder from the parsed paths from the file system
#
# Variables can be specified using = or +=
# = will clear the contents of that variable both specified from the file or the ones parsed
# from the file system
# += will add the values to the previous ones in the file or the ones parsed from the file
# system
#
# The PG can be used to detect errors in this file, just create a new project with this addon
# and the PG will write to the console the kind of error and in which line it is

meta:
	ADDON_NAME = ofx3DGS
	ADDON_DESCRIPTION = 3D Gaussian Splatting renderer with GPU culling, projection and radix sort
	ADDON_AUTHOR = Takayuki Nakamura
	ADDON_TAGS = "gaussian splatting" "3dgs" "splat" "point cloud" "rendering"
	ADDON_URL = https://github.com/nakamuraprocess/ofx3DGS

common:
	# No other addons are required by the addon itself.
	# (The example uses ofxImGui, which is added to the example project, not here.)
	# ADDON_DEPENDENCIES =

	# The shaders are loaded at runtime from addons/ofx3DGS/shaders/,
	# so they are not part of the build.
	ADDON_SOURCES_EXCLUDE = shaders/%

	# Requires C++17 (default in openFrameworks 0.12)
	# ADDON_CPPFLAGS = -std=c++17

linux64:
	# std::thread is used only by the CPU sort path (macOS), nothing extra needed here

linux:

win_cb:

vs:

linuxarmv6l:

linuxarmv7l:

android/armeabi:

android/armeabi-v7a:

ios:

osx:
	# macOS uses the OpenGL 4.1 CPU sort path (no compute shaders)

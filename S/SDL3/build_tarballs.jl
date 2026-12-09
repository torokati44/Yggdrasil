# Note that this script can accept some limited command-line arguments, run
# `julia build_tarballs.jl --help` to see a usage message.
using BinaryBuilder, Pkg

name = "SDL3"
version = v"3.4.22"

sources = [
    GitSource("https://github.com/libsdl-org/SDL.git",
              "4efb4a0d95e8187a77f2574d197e6843e483c5bf";
              tag="release-$(version)"),
]

script = raw"""
cd $WORKSPACE/srcdir/SDL
# SDL links the libraries of X11. It loads the libraries of Wayland by their file
# names, which finds those that Wayland_jll and xkbcommon_jll opened, because
# libdecor can only be loaded so: libdecor draws the frames of a window only on a
# Wayland compositor that draws none, and it brings Pango and Cairo, so SDL loads
# the libdecor of the system when there is one. The wayland-scanner of the
# target does not run on the build host, and without a scanner SDL leaves out
# its Wayland driver.
cmake -B build \
    -DCMAKE_INSTALL_PREFIX=${prefix} \
    -DCMAKE_TOOLCHAIN_FILE=${CMAKE_TARGET_TOOLCHAIN} \
    -DCMAKE_BUILD_TYPE=Release \
    -DSDL_STATIC=OFF \
    -DSDL_TEST_LIBRARY=OFF \
    -DSDL_X11_SHARED=OFF \
    -DSDL_WAYLAND_SHARED=ON \
    -DSDL_WAYLAND_LIBDECOR_SHARED=ON \
    -DWAYLAND_SCANNER=${host_bindir}/wayland-scanner
cmake --build build --parallel ${nproc}
cmake --install build
install_license LICENSE.txt
"""

platforms = supported_platforms()

products = [
    LibraryProduct(["libSDL3", "SDL3"], :libsdl3),
]

x11_platforms = filter(p -> Sys.islinux(p) || Sys.isfreebsd(p), platforms)
linux_platforms = filter(Sys.islinux, platforms)

dependencies = [
    BuildDependency("Xorg_xorgproto_jll"; platforms=x11_platforms),
    BuildDependency("Wayland_protocols_jll"; platforms=x11_platforms),
    BuildDependency("libdecor_jll"; platforms=filter(p -> arch(p) != "armv6l", linux_platforms)),
    HostBuildDependency("Wayland_jll"),
    Dependency("Xorg_libX11_jll"; compat="1.8.14", platforms=x11_platforms),
    Dependency("Xorg_libXext_jll"; compat="1.3.8", platforms=x11_platforms),
    Dependency("Xorg_libXcursor_jll"; compat="1.2.4", platforms=x11_platforms),
    Dependency("Xorg_libXi_jll"; compat="1.8.5", platforms=x11_platforms),
    Dependency("Xorg_libXfixes_jll"; compat="6.0.2", platforms=x11_platforms),
    Dependency("Xorg_libXrandr_jll"; compat="1.5.6", platforms=x11_platforms),
    Dependency("Xorg_libXScrnSaver_jll"; compat="1.2.5", platforms=x11_platforms),
    Dependency("Xorg_libXtst_jll"; compat="1.2.6", platforms=x11_platforms),
    # SDL's Wayland code needs the wl_fixes version 2 of the headers of Wayland 1.26.
    Dependency("Wayland_jll"; compat="1.26.0", platforms=x11_platforms),
    Dependency("xkbcommon_jll"; compat="1.13.0", platforms=x11_platforms),
    Dependency("Dbus_jll"; compat="1.16.2", platforms=x11_platforms),
    Dependency("Libglvnd_jll"; compat="1.7.1", platforms=x11_platforms),
    Dependency("alsa_jll"; compat="1.2.15", platforms=linux_platforms),
]

build_tarballs(ARGS, name, version, sources, script, platforms, products, dependencies;
               julia_compat="1.6")

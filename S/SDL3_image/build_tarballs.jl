# Note that this script can accept some limited command-line arguments, run
# `julia build_tarballs.jl --help` to see a usage message.
using BinaryBuilder, Pkg

name = "SDL3_image"
version = v"3.4.10"

sources = [
    GitSource("https://github.com/libsdl-org/SDL_image.git",
              "9c8724d8d375b5576571ab1da7dd4ae384406308";
              tag="release-$(version)"),
]

# SDL_image loads the library of a format by its file name the first time that it
# reads or writes that format. Each JLL of a format opens its library when it
# loads, so that is the library that SDL_image finds, and a program that reads no
# such format needs no library of it.
script = raw"""
cd $WORKSPACE/srcdir/SDL_image
cmake -B build \
    -DCMAKE_INSTALL_PREFIX=${prefix} \
    -DCMAKE_TOOLCHAIN_FILE=${CMAKE_TARGET_TOOLCHAIN} \
    -DCMAKE_BUILD_TYPE=Release \
    -DSDLIMAGE_SAMPLES=OFF \
    -DSDLIMAGE_VENDORED=OFF
cmake --build build --parallel ${nproc}
cmake --install build
install_license LICENSE.txt
"""

platforms = supported_platforms()

products = [
    LibraryProduct(["libSDL3_image", "SDL3_image"], :libsdl3_image),
]

dependencies = [
    Dependency("SDL3_jll"; compat="3.4.22"),
    Dependency("libpng_jll"; compat="1.6.59"),
    Dependency("Libtiff_jll"; compat="4.7.3"),
    Dependency("libwebp_jll"; compat="1.6.1"),
]

build_tarballs(ARGS, name, version, sources, script, platforms, products, dependencies;
               julia_compat="1.6")

# Note that this script can accept some limited command-line arguments, run
# `julia build_tarballs.jl --help` to see a usage message.
using BinaryBuilder, Pkg

name = "SDL3_ttf"
version = v"3.2.2"

sources = [
    GitSource("https://github.com/libsdl-org/SDL_ttf.git",
              "a1ce3670aec736ecbf0936c43f2f0cc53aa61e5b";
              tag="release-$(version)"),
]

# No JLL builds plutosvg, so color emoji stay off.
script = raw"""
cd $WORKSPACE/srcdir/SDL_ttf
cmake -B build \
    -DCMAKE_INSTALL_PREFIX=${prefix} \
    -DCMAKE_TOOLCHAIN_FILE=${CMAKE_TARGET_TOOLCHAIN} \
    -DCMAKE_BUILD_TYPE=Release \
    -DSDLTTF_SAMPLES=OFF \
    -DSDLTTF_VENDORED=OFF \
    -DSDLTTF_HARFBUZZ=ON \
    -DSDLTTF_PLUTOSVG=OFF
cmake --build build --parallel ${nproc}
cmake --install build
install_license LICENSE.txt
"""

platforms = supported_platforms()

products = [
    LibraryProduct(["libSDL3_ttf", "SDL3_ttf"], :libsdl3_ttf),
]

dependencies = [
    Dependency("SDL3_jll"; compat="3.4.22"),
    Dependency("FreeType2_jll"; compat="2.15.0"),
    Dependency("HarfBuzz_jll"; compat="100.15002.0"),
]

build_tarballs(ARGS, name, version, sources, script, platforms, products, dependencies;
               julia_compat="1.6")

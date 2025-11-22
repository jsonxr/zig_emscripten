# webgpu app in zig


- [Build an app with WebGPU](https://developer.chrome.com/docs/web-platform/webgpu/build-app) - webgpu native c++ app, emscripten example

This repo vendors `dawn` or `emsdk`. Clone those projects manually into the `dawn` and `emsdk` folders before building.  `emsdk` can actually be anywhere on your machine as long as you source in `emsdk_env.sh` from that folder.

# Build - native

build dawn static library
```sh
git clone https://github.com/google/dawn.git dawn
cd lib/dawn
cmake -G Ninja -B out \
  -DDAWN_USE_GLFW=ON \
  -DCMAKE_BUILD_TYPE=Release \
  -DDAWN_FETCH_DEPENDENCIES=ON \
  -DDAWN_ENABLE_EMSDK=ON \
  -DDAWN_ENABLE_WEBGPU_SAFETY=ON \
  -DBUILD_SHARED_LIBS=OFF \
  -DDAWN_BUILD_SAMPLES=OFF \
  -DDAWN_BUILD_MONOLITHIC_LIBRARY=STATIC \
  -DDAWN_ENABLE_INSTALL=OFF \
  -DTINT_BUILD_WGSL_WRITER=OFF \
  -DTINT_BUILD_GLSL_VALIDATOR=OFF
autoninja -C out
```

compile app
```sh
# compile
cd cpp-dawn
cmake -B out/native
cmake --build out/native
# run
./build/app
```

<!-- # Build - webassembly

```sh
cd emsdk
./emsdk install latest
./emsdk activate latest
source ./emsdk_env.sh
cd ..

emcmake cmake -B out/web
cmake --build out/web
npx http-server out/web
open http://127.0.0.1:8080/app.html
```

Prerequisites

- python
- cmake (version >= 3.22)
- cpp (which?) -->

# Build

```sh
# Web
bin/install.sh
zig build -Dtarget=wasm32-emscripten
npx http-server zig-out/web # Look at console.logs...

# Native
zig build
zig-out/bin/temp
```

- [dawn](docs/DAWN.md)
- [emscripten](docs/EMSCRIPTEN.md)

## versions
- zig: 0.15.2
- emscripten: 4.0.18
- wasm32

## References

- [seyhajin/webgpu-wasm-zig](https://github.com/seyhajin/webgpu-wasm-zig)
- [zig-gamedev/zgpu](https://github.com/zig-gamedev/zgpu) - Uses the C++ version and michal-z's static binaries to compile
- [hexops-graveyard/mach-gpu](https://github.com/hexops-graveyard/mach-gpu/tree/4743eb5b485d97afdc0be8ad111aa1a3e5a884d8) - Unmaintained implementation of a gpu
- [dawn on native questions](https://groups.google.com/g/dawn-graphics/c/KdJERoKG4No)
- [webgpu emscripten/native](https://x.com/quicksave2k/status/1681920320616185856)

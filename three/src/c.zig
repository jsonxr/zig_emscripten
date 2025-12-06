const std = @import("std");
const builtin = @import("builtin");

pub const c = if (builtin.target.os.tag == .emscripten)
    @import("c_wasm.zig").c
else
    @import("c_native.zig").c;

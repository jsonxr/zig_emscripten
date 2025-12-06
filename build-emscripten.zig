const std = @import("std");
const builtin = @import("builtin");

pub fn build(_: *std.Build) void {
}

pub const EmccStepOptions = struct {
    mod_main: *std.Build.Module,
    optimize: std.builtin.OptimizeMode,
    output_path: []const u8,
    shell_file: std.Build.LazyPath,
    emsdk: *std.Build.Dependency,
    public_dir: ?std.Build.LazyPath = null,
};

pub fn createEmccStep(b: *std.Build, opts: EmccStepOptions) *std.Build.Step {
    const emsdk_dep = opts.emsdk;

    opts.mod_main.addSystemIncludePath(emsdk_dep.path(
        "upstream/emscripten/cache/ports/emdawnwebgpu/emdawnwebgpu_pkg/webgpu/include/",
    ));
    opts.mod_main.addSystemIncludePath(emsdk_dep.path("upstream/emscripten/cache/sysroot/include/"));
    opts.mod_main.single_threaded = true;

    const lib = b.addLibrary(.{
        .name = "lib_main",
        .root_module = opts.mod_main,
    });
    lib.linkLibC();

    const emcc_exe = switch (builtin.os.tag) {
        .windows => "emcc.bat",
        else => "emcc",
    };
    const emcc_path = emSdkLazyPath(b, emsdk_dep, &.{ "upstream", "emscripten", emcc_exe });
    const cmd = b.addSystemCommand(&.{emcc_path.getPath(b)});
    cmd.setName("emcc");
    cmd.addFileArg(lib.getEmittedBin());
    cmd.step.dependOn(&lib.step);

    if (opts.public_dir) |public_dir| {
        const mkdir = b.addInstallDirectory(.{
            .source_dir = public_dir,
            .install_dir = .{ .custom = "web" },
            .install_subdir = "",
        });
        cmd.step.dependOn(&mkdir.step);
    }

    cmd.addArg("-o");
    cmd.addArg(opts.output_path);
    cmd.addPrefixedFileArg("--shell-file=", opts.shell_file);
    cmd.addArg("--use-port=emdawnwebgpu");
    cmd.addArg("-sUSE_GLFW=3");
    // cmd.addArg("-sUSE_PTHREADS=1");
    // cmd.addArg("-sWASM_WORKERS=1"); // atomics
    // cmd.addArg("-pthread");
    // cmd.addArg("-sPTHREAD_POOL_SIZE=8");
    //cmd.addArg("-sSHARED_MEMORY=1");
    //cmd.addArg("-sINITIAL_MEMORY=2GB");
    // -s PROXY_TO_PTHREAD=1   # optional, depends on design


    //"-sUSE_OFFSET_CONVERTER",
    // "-sASYNCIFY=1", // Promises from js? This was enabled but doesn't seem to break anything
    // "-sINITIAL_MEMORY=2147483648", // 2Gb to start... Does this work? when changing to -sMALLOC=emmalloc-memvalidate-verbose i still see lots of memory requests
    // "-sSTACK_SIZE=65536", // Default is 64 * 1024 = 65536
    // "-sFILESYSTEM=0", Doesn't seem to affect anything
    // "-sSTRICT", //
    // "-sINCOMING_MODULE_JS_API=print,canvas",
    // "-sDYNAMIC_EXECUTION=0",

    switch (opts.optimize) {
        .Debug => cmd.addArg("-sMALLOC=emmalloc-memvalidate"), // debug validation
        else => cmd.addArg("-sMALLOC=emmalloc"), // a simple and compact malloc designed for emscripten
    }

    switch (opts.optimize) {
        .Debug => cmd.addArg("-O0"), // No optimizations
        .ReleaseFast, .ReleaseSafe => cmd.addArg("-O3"), // Max optimizations suitable for release
        .ReleaseSmall => cmd.addArg("-Oz"), // Trades some speed for smaller wasm file
    }

    switch (opts.optimize) {
        .Debug => cmd.addArg("-g2"), // preserve js whitespace and function names in compiled code
        else => cmd.addArg("-g0"), // Make no effort to keep code debuggable
    }

    switch (opts.optimize) {
        .Debug => cmd.addArg("-sASSERTIONS=2"), // Might be very slow..., 1 may be better if it's too much
        else => cmd.addArg("-sASSERTIONS=0"),
    }

    switch (opts.optimize) {
        .Debug => cmd.addArg("-sSTACK_OVERFLOW_CHECK=2"), // heavy checking in debug
        else => cmd.addArg("-sSTACK_OVERFLOW_CHECK=0"), // disable for release
    }

    if (opts.optimize == .Debug) {
        cmd.addArg("-sSAFE_HEAP=1"); // check each write to the heap (segfaults in native)
        cmd.addArg("-sVERBOSE");
    }

    return &cmd.step;
}

// helper function to build a LazyPath from the emsdk root and provided path components
pub fn emSdkLazyPath(b: *std.Build, emsdk: *std.Build.Dependency, sub_paths: []const []const u8) std.Build.LazyPath {
    return emsdk.path(b.pathJoin(sub_paths));
}


fn createEmsdkStep(b: *std.Build, emsdk: *std.Build.Dependency) *std.Build.Step.Run {
    if (builtin.os.tag == .windows) {
        return b.addSystemCommand(&.{emSdkLazyPath(b, emsdk, &.{"emsdk.bat"}).getPath(b)});
    } else {
        const step = b.addSystemCommand(&.{"bash"});
        step.addArg(emSdkLazyPath(b, emsdk, &.{"emsdk"}).getPath(b));
        return step;
    }
}

// One-time setup of the Emscripten SDK (runs 'emsdk install + activate'). If the
// SDK had to be setup, a run step will be returned which should be added
// as dependency to the sokol library (since this needs the emsdk in place),
// if the emsdk was already setup, null will be returned.
// NOTE: ideally this would go into a separate emsdk-zig package
// NOTE 2: the file exists check is a bit hacky, it would be cleaner
// to build an on-the-fly helper tool which takes care of the SDK
// setup and just does nothing if it already happened
// NOTE 3: this code works just fine when the SDK version is updated in build.zig.zon
// since this will be cloned into a new zig cache directory which doesn't have
// an .emscripten file yet until the one-time setup.
pub fn emSdkSetupStep(b: *std.Build) !?*std.Build.Step.Run {
    const emsdk = b.dependency("emsdk", .{});
    const dot_emsc_path = emSdkLazyPath(b, emsdk, &.{".emscripten"}).getPath(b);
    const dot_emsc_exists = !std.meta.isError(std.fs.accessAbsolute(dot_emsc_path, .{}));
    if (!dot_emsc_exists) {
        const emsdk_install = createEmsdkStep(b, emsdk);
        emsdk_install.addArgs(&.{ "install", "latest" });
        const emsdk_activate = createEmsdkStep(b, emsdk);
        emsdk_activate.addArgs(&.{ "activate", "latest" });
        emsdk_activate.step.dependOn(&emsdk_install.step);
        return emsdk_activate;
    } else {
        return null;
    }
}

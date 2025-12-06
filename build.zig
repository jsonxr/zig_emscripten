const std = @import("std");
const emscripten_helpers = @import("build-emscripten.zig");


// VSCODE sets the target we want for our code completions and warnings
const VSCODE: std.Target.Query = .{};
//const VSCODE: std.Target.Query = .{ .cpu_arch = .wasm32, .os_tag = .emscripten };

pub fn build(b: *std.Build) !void {
    const target = b.standardTargetOptions(.{ .default_target = VSCODE });
    const optimize = b.standardOptimizeOption(.{});

    // Get the three dependency
    const three_dep = b.dependency("three", .{
        .target = target,
        .optimize = optimize,
    });
    const mod_three = three_dep.module("three");

    const mod_root = b.addModule("rootlib", .{
        .root_source_file = b.path("src/root.zig"),
        .target = target,
        .optimize = optimize,
        .imports = &.{
            .{ .name = "three", .module = mod_three },
        },
    });

    const mod_main = b.addModule("main", .{
        .root_source_file = b.path("src/main.zig"),
        .target = target,
        .optimize = optimize,
        .imports = &.{
            .{ .name = "three", .module = mod_three },
            .{ .name = "rootlib", .module = mod_root },
        },
    });


    if (target.result.cpu.arch.isWasm()) {
        // wasm

        const emsdk_dep = b.dependency("emsdk", .{});
        // const emscripten_dep = b.dependency("emscripten", .{});
        // _ = emscripten_dep;
        const opt_emsdk_setup_step = try emscripten_helpers.emSdkSetupStep(b);

        const emcc_step = emscripten_helpers.createEmccStep(b, .{
            .emsdk = emsdk_dep,
            .mod_main = mod_main,
            .optimize = optimize,
            .output_path = b.fmt("zig-out/web/index.html", .{}),
            .shell_file = b.path("src/html/shell.html"),
            .public_dir = b.path("public"),
        });

        if (opt_emsdk_setup_step) |emsdk_setup_step| {
            emcc_step.dependOn(&emsdk_setup_step.step);
        }


        b.getInstallStep().dependOn(emcc_step);
    } else {
        // native
        const exe = b.addExecutable(.{
            .name = "temp",
            .root_module = mod_main,
        });
        b.installArtifact(exe);

        const run_step = b.step("run", "Run the app");
        const run_cmd = b.addRunArtifact(exe);
        run_step.dependOn(&run_cmd.step);
        run_cmd.step.dependOn(b.getInstallStep());

        if (b.args) |args| {
            run_cmd.addArgs(args);
        }


    }

}

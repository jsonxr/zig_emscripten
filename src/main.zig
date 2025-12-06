const std = @import("std");
const root = @import("rootlib");

const assert = std.debug.assert;

pub fn main() !void {
    // Prints to stderr, ignoring potential errors.
    std.debug.print("All your {s} are belong to us.\n", .{"codebase"});

    std.log.scoped(.webgpu).info("info msg", .{});
    std.log.scoped(.webgpu).debug("debug msg", .{});
    std.log.scoped(.webgpu).warn("warn msg", .{});
    std.log.scoped(.webgpu).err("err msg", .{});

    try root.doit();
    try root.bufferedPrint();

    // const thread1 = try std.Thread.spawn(.{}, testTls, .{});
    // const thread2 = try std.Thread.spawn(.{}, testTls, .{});


    // std.debug.print("Main thread ID: {any}\n", .{std.Thread.getCurrentId()});
    // //std.debug.print("Spawned thread handle ID from main: {any}\n", .{thread2.getCurrentId()});


    // testTls();
    // thread1.join();
    // thread2.join();
}

// fn testTls() void {
//     assert(x == 1234);
//     x += 1;
//     assert(x == 1235);
//     std.debug.print("Inside spawned thread. My ID: {any}\n", .{std.Thread.getCurrentId()});
// }

// threadlocal var x: i32 = 1234;
const std = @import("std");
const root = @import("rootlib");
// const three = @import("three");
// const Application = three.Application;

pub fn main() !void {
    // Prints to stderr, ignoring potential errors.
    std.debug.print("All your {s} are belong to us.\n", .{"codebase"});

    std.log.scoped(.webgpu).info("info msg", .{});
    std.log.scoped(.webgpu).debug("debug msg", .{});
    std.log.scoped(.webgpu).warn("warn msg", .{});
    std.log.scoped(.webgpu).err("err msg", .{});

    // var application = Application.init(std.heap.page_allocator) catch |err| {
    //     std.debug.print("Failed to initialize Application: {s}\n", .{@errorName(err)});
    //     return err;
    // };
    // defer application.deinit();
    // application.run();

    try root.bufferedPrint();
}

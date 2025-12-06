const std = @import("std");



pub const Application = struct {
    allocator: std.mem.Allocator,

    pub fn init(allocator: std.mem.Allocator) !Application {
        return .{ .allocator = allocator };
    }

    pub fn deinit(self: *Application) void {
        self.* = undefined;
    }

    pub fn run(self: *Application) void {
        _ = self;
      // Stdout is for the actual output of your application, for example if you
      // are implementing gzip, then only the compressed bytes should be sent to
      // stdout, not any debugging messages.
      var stdout_buffer: [1024]u8 = undefined;
      var stdout_writer = std.fs.File.stdout().writer(&stdout_buffer);
      const stdout = &stdout_writer.interface;

      stdout.print("Inside Application.run.\n", .{}) catch |err| {
          std.debug.print("Failed to write run output: {s}\n", .{@errorName(err)});
          return;
      };
      stdout.flush() catch |err| {
          std.debug.print("Failed to flush run output: {s}\n", .{@errorName(err)});
      };
    }
};

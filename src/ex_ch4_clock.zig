const std = @import("std");
const Tuple = @import("Tuple.zig");
const Matrix = @import("Matrix.zig");
const Transformation = @import("Transformation.zig");
const Canvas = @import("Canvas.zig");
const Color = @import("Color.zig");
const expect = std.testing.expect;
const expectEqual = std.testing.expectEqual;
const assert = std.debug.assert;
const pi = std.math.pi;

pub fn main(init: std.process.Init) !void {
    var hour_points: [12]Tuple = undefined;
    // We assume the clock is oriented along the x-z plane,
    // i.e. the y axis goes through the centre of the clock
    // Hence, 12 o'clock would be at z = 1
    hour_points[0] = Tuple.point(0, 0, 1);

    for (1..12) |hr| {
        // circle has 2pi rads, so each hour is rotated by 2pi/12
        const rotation = Transformation.rotation_y(@as(f64, @floatFromInt(hr)) * 2 * pi / 12.0);
        hour_points[hr] = rotation.multiplyByTuple(hour_points[0]);
        std.debug.print("{}: {} {} {}\n", .{ hr, hour_points[hr].x, hour_points[hr].y, hour_points[hr].z });
    }

    const width = 100;
    const height = 100;
    const radius = height * 3 / 8;
    const centre_x = width / 2;
    const centre_y = height / 2;
    const red = Color.init(1, 0, 0);

    var debug_allocator = std.heap.DebugAllocator(.{}).init;
    defer std.debug.assert(debug_allocator.deinit() == .ok);
    const allocator = debug_allocator.allocator();

    var canvas = try Canvas.init(allocator, width, height);
    defer canvas.deinit(allocator);

    for (0..12) |hr| {
        const x = @as(usize, @intFromFloat(hour_points[hr].x * radius + centre_x));
        const y = @as(usize, @intFromFloat(hour_points[hr].z * radius + centre_y));
        canvas.writePixel(x, y, red);
    }

    // Option 1 - write to an Allocating Writer (dynamic memory)
    // var alloc = std.Io.Writer.Allocating.init(std.testing.allocator);
    // defer alloc.deinit();
    // try canvas.writePPM(&alloc.writer);
    // const ppm = alloc.written();

    // Option 2 - write to a file
    var file = try std.Io.Dir.cwd().createFile(init.io, "ex_ch4_clock.ppm", .{ .truncate = true });
    defer file.close(init.io);
    var buffer: [4096]u8 = undefined;
    var file_writer = file.writer(init.io, &buffer);
    try canvas.writePPM(&file_writer.interface);
    try file_writer.flush();
}

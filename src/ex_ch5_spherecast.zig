const std = @import("std");
const Tuple = @import("Tuple.zig");
const Matrix = @import("Matrix.zig");
const Transformation = @import("Transformation.zig");
const Canvas = @import("Canvas.zig");
const Color = @import("Color.zig");
const Sphere = @import("Sphere.zig");
const Ray = @import("Ray.zig");
const expect = std.testing.expect;
const expectEqual = std.testing.expectEqual;
const assert = std.debug.assert;
const pi = std.math.pi;

pub fn main(init: std.process.Init) !void {
    const ray_origin = Tuple.point(0, 0, -5);
    const wall_z: f64 = 10;
    const wall_size: f64 = 7;
    const canvas_side: usize = 100;
    const pixel_size: f64 = wall_size / @as(f64, @floatFromInt(canvas_side));
    const half = wall_size / 2;

    // Canvas and allocator
    var debug_allocator = std.heap.DebugAllocator(.{}).init;
    defer std.debug.assert(debug_allocator.deinit() == .ok);
    const allocator = debug_allocator.allocator();

    // smp_allocator
    // const allocator = std.heap.smp_allocator;

    // ArenaAllocator
    // var arena = std.heap.ArenaAllocator.init(std.heap.page_allocator);
    // defer arena.deinit();
    // const allocator = arena.allocator();

    var canvas = try Canvas.init(allocator, canvas_side, canvas_side);
    defer canvas.deinit(allocator);

    const color = Color.init(1, 0, 0);
    var shape = Sphere.initAtOrigin(999);
    shape.setTransform(&Transformation.scaling(1, 0.5, 1));

    for (0..canvas_side) |y| {
        const world_y = half - pixel_size * @as(f64, @floatFromInt(y)); // ???
        for (0..canvas_side) |x| {
            const world_x = -half + pixel_size * @as(f64, @floatFromInt(x));
            const position = Tuple.point(world_x, world_y, wall_z);
            const r = Ray.init(ray_origin, position.subtract(ray_origin).normalize());
            const xs = shape.intersect(&r);
            const hit = xs.hit();
            if (hit != null) {
                canvas.writePixel(x, y, color);
            }
        }
    }

    var file = try std.Io.Dir.cwd().createFile(init.io, "ex_ch5_spherecast.ppm", .{ .truncate = true });
    defer file.close(init.io);
    var buffer: [4096]u8 = undefined;
    var file_writer = file.writer(init.io, &buffer);
    try canvas.writePPM(&file_writer.interface);
    try file_writer.flush();
}

const std = @import("std");
const Tuple = @import("Tuple.zig");
const Matrix = @import("Matrix.zig");
const Transformation = @import("Transformation.zig");
const Canvas = @import("Canvas.zig");
const Color = @import("Color.zig");
const Sphere = @import("Sphere.zig");
const Ray = @import("Ray.zig");
const Light = @import("Light.zig");
const Material = @import("Material.zig");
const expect = std.testing.expect;
const expectEqual = std.testing.expectEqual;
const assert = std.debug.assert;
const pi = std.math.pi;

pub fn main(init: std.process.Init) !void {
    const ray_origin = Tuple.point(0, 0, -5);
    const wall_z: f64 = 10;
    const wall_size: f64 = 7;
    const canvas_side: usize = 1000;
    const pixel_size: f64 = wall_size / @as(f64, @floatFromInt(canvas_side));
    const half = wall_size / 2;

    // Canvas and allocator
    var debug_allocator = std.heap.DebugAllocator(.{}).init;
    defer std.debug.assert(debug_allocator.deinit() == .ok);
    const allocator = debug_allocator.allocator();

    var canvas = try Canvas.init(allocator, canvas_side, canvas_side);
    defer canvas.deinit(allocator);

    var shape = Sphere.init(999);
    shape.material = Material.init();
    shape.material.color = Color.init(1, 0.2, 1);

    const light_position = Tuple.point(-10, 10, -10);
    const light_color = Color.init(1, 1, 1);
    const light = Light.point_light(light_position, light_color);

    // squashes the sphere along the y-axis
    // shape.setTransform(&Transformation.scaling(1, 0.5, 1));

    for (0..canvas_side) |y| {
        const world_y = half - pixel_size * @as(f64, @floatFromInt(y)); // ???
        for (0..canvas_side) |x| {
            const world_x = -half + pixel_size * @as(f64, @floatFromInt(x));
            const position = Tuple.point(world_x, world_y, wall_z);
            const r = Ray.init(ray_origin, position.subtract(ray_origin).normalize());
            const xs = shape.intersect(&r);
            const maybe_hit = xs.hit();
            if (maybe_hit) |hit| {
                const point = r.position(hit.t);
                const normal = hit.object.normal_at(point);
                const eye = r.direction.multiplyByScalar(-1);
                const c = hit.object.material.lighting(light, point, eye, normal);
                canvas.writePixel(x, y, c);
            }
        }
    }

    var file = try std.Io.Dir.cwd().createFile(init.io, "ex_ch6_sphere3d.ppm", .{ .truncate = true });
    defer file.close(init.io);
    var buffer: [4096]u8 = undefined;
    var file_writer = file.writer(init.io, &buffer);
    try canvas.writePPM(&file_writer.interface);
    try file_writer.flush();
}

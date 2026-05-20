const Sphere = @This();

const std = @import("std");
const float = @import("float.zig");
const Tuple = @import("Tuple.zig");
const Intersection = @import("Intersection.zig");
const Ray = @import("Ray.zig");
const expect = std.testing.expect;
const expectEqual = std.testing.expectEqual;
const assert = std.debug.assert;

id: usize,
origin: Tuple,

// pub const SphereIntersections = struct {
//     len: usize,
//     items: [2]Intersection,

//     pub fn slice(self: *const SphereIntersections) []const Intersection {
//         return self.items[0..self.len];
//     }
// }

pub fn initAtOrigin(id: usize) Sphere {
    return Sphere{
        .id = id,
        .origin = Tuple.point(0, 0, 0),
    };
}

pub const Local2Intersection = struct {
    len: usize,
    items: [2]Intersection,
};

pub fn intersect(self: *const Sphere, ray: *const Ray) Local2Intersection {
    const sphere_to_ray = ray.origin.subtract(self.origin);
    assert(sphere_to_ray.isVector());
    const a = ray.direction.dot(ray.direction);
    const b = ray.direction.dot(sphere_to_ray) * 2;
    const c = sphere_to_ray.dot(sphere_to_ray) - 1;
    const discriminant = b * b - 4 * a * c;
    if (discriminant < 0) {
        return .{ .len = 0, .items = undefined };
    }
    const t1 = (-b - @sqrt(discriminant)) / (2 * a);
    const t2 = (-b + @sqrt(discriminant)) / (2 * a);
    return .{ .len = 2, .items = .{
        .{ .t = t1, .object = self },
        .{ .t = t2, .object = self },
    } };
}

test "A ray intersects a sphere at two points" {
    const r = Ray.init(Tuple.point(0, 0, -5), Tuple.vector(0, 0, 1));
    const s = Sphere.initAtOrigin(1);
    const xs = s.intersect(&r);
    try expectEqual(xs.len, 2);
    try expect(float.equal(xs.items[0].t, 4.0));
    try expect(float.equal(xs.items[1].t, 6.0));
}

test "A ray intersects a sphere at a tangent" {
    const r = Ray.init(Tuple.point(0, 1, -5), Tuple.vector(0, 0, 1));
    const s = Sphere.initAtOrigin(1);
    const xs = s.intersect(&r);
    try expectEqual(xs.len, 2);
    try expect(float.equal(xs.items[0].t, 5.0));
    try expect(float.equal(xs.items[1].t, 5.0));
}

test "A ray misses a sphere" {
    const r = Ray.init(Tuple.point(0, 2, -5), Tuple.vector(0, 0, 1));
    const s = Sphere.initAtOrigin(1);
    const xs = s.intersect(&r);
    try expectEqual(xs.len, 0);
}

test "A ray originates inside a sphere" {
    const r = Ray.init(Tuple.point(0, 0, 0), Tuple.vector(0, 0, 1));
    const s = Sphere.initAtOrigin(1);
    const xs = s.intersect(&r);
    try expectEqual(xs.len, 2);
    try expect(float.equal(xs.items[0].t, -1.0));
    try expect(float.equal(xs.items[1].t, 1.0));
}

test "A sphere is behind a ray" {
    const r = Ray.init(Tuple.point(0, 0, 5), Tuple.vector(0, 0, 1));
    const s = Sphere.initAtOrigin(1);
    const xs = s.intersect(&r);
    try expectEqual(xs.len, 2);
    try expect(float.equal(xs.items[0].t, -6.0));
    try expect(float.equal(xs.items[1].t, -4.0));
}

test "Intersect sets the object on the intersection" {
    const r = Ray.init(Tuple.point(0, 0, -5), Tuple.vector(0, 0, 1));
    const s = Sphere.initAtOrigin(1);
    const xs = s.intersect(&r);
    try expectEqual(xs.len, 2);
    try expectEqual(xs.items[0].object, &s);
    try expectEqual(xs.items[1].object, &s);
}

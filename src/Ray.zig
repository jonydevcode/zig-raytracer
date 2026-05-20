const Ray = @This();

const std = @import("std");
const float = @import("float.zig");
const Tuple = @import("Tuple.zig");
const Sphere = @import("Sphere.zig");
const Intersection = @import("Intersection.zig");
const IntersectionList = @import("IntersectionList.zig");
const expect = std.testing.expect;
const expectEqual = std.testing.expectEqual;
const assert = std.debug.assert;

origin: Tuple, // point
direction: Tuple, // vector

pub fn init(origin: Tuple, direction: Tuple) Ray {
    return Ray{
        .origin = origin,
        .direction = direction,
    };
}

pub fn position(self: *const Ray, t: f64) Tuple {
    return self.origin.add(self.direction.multiplyByScalar(t));
}

test "Computing a point from a distance" {
    const ray = Ray.init(Tuple.point(2, 3, 4), Tuple.vector(1, 0, 0));
    try expect(ray.position(0).equal(Tuple.point(2, 3, 4)));
    try expect(ray.position(1).equal(Tuple.point(3, 3, 4)));
    try expect(ray.position(-1).equal(Tuple.point(1, 3, 4)));
    try expect(ray.position(2.5).equal(Tuple.point(4.5, 3, 4)));
}

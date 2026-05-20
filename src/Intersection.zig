const Intersection = @This();

const std = @import("std");
const float = @import("float.zig");
const Tuple = @import("Tuple.zig");
const Sphere = @import("Sphere.zig");
const expect = std.testing.expect;
const expectEqual = std.testing.expectEqual;
const assert = std.debug.assert;

t: f64,
object: *const Sphere,

pub fn init(t: f64, object: *const Sphere) Intersection {
    return Intersection{ .t = t, .object = object };
}

pub fn equal(self: Intersection, other: Intersection) bool {
    return float.equal(self.t, other.t) and self.object == other.object;
}

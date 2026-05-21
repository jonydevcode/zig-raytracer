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

const max_batch_len = 4;

pub const Batch = struct {
    len: usize = 0,
    items: [max_batch_len]Intersection = undefined,

    pub fn slice(self: *const Batch) []const Intersection {
        return self.items[0..self.len];
    }

    pub fn append(self: *Batch, item: Intersection) void {
        self.items[self.len] = item;
        self.len += 1;
    }

    pub fn hit(self: *const Batch) ?Intersection {
        var lowest_positive_t: ?f64 = null;
        var hit_intersection: ?Intersection = null;
        for (0..self.len) |i| {
            const intersection = self.items[i];
            if (float.greaterThanOrEqual(intersection.t, 0)) {
                if (lowest_positive_t) |old_val| {
                    if (float.lessThan(intersection.t, old_val)) {
                        lowest_positive_t = intersection.t;
                        hit_intersection = intersection;
                    }
                } else {
                    lowest_positive_t = intersection.t;
                    hit_intersection = intersection;
                }
            }
        }
        return hit_intersection;
    }
};

pub fn init(t: f64, object: *const Sphere) Intersection {
    return Intersection{ .t = t, .object = object };
}

pub fn equal(self: Intersection, other: Intersection) bool {
    return float.equal(self.t, other.t) and self.object == other.object;
}

test "The hit, when all intersections have positive t" {
    const s = Sphere.initAtOrigin(0);
    const int1 = Intersection.init(1, &s);
    const int2 = Intersection.init(2, &s);
    var xs = Batch{};
    xs.append(int1);
    xs.append(int2);
    const i = xs.hit() orelse return error.TestExpectedNonNull;
    try expect(i.equal(int1));
}

test "The hit, when some intersections have negative t" {
    const s = Sphere.initAtOrigin(0);
    const int1 = Intersection.init(-1, &s);
    const int2 = Intersection.init(2, &s);
    var xs = Batch{};
    xs.append(int1);
    xs.append(int2);
    const i = xs.hit() orelse return error.TestExpectedNonNull;
    try expect(i.equal(int2));
}

test "The hit, when all intersections have negative t" {
    const s = Sphere.initAtOrigin(0);
    const int1 = Intersection.init(-2, &s);
    const int2 = Intersection.init(-1, &s);
    var xs = Batch{};
    xs.append(int1);
    xs.append(int2);
    const i = xs.hit();
    try expect(i == null);
}

test "The hit is always the lowest nonnegative intersection" {
    const s = Sphere.initAtOrigin(0);
    const int1 = Intersection.init(5, &s);
    const int2 = Intersection.init(7, &s);
    const int3 = Intersection.init(-3, &s);
    const int4 = Intersection.init(2, &s);
    var xs = Batch{};
    xs.append(int1);
    xs.append(int2);
    xs.append(int3);
    xs.append(int4);
    const i = xs.hit() orelse return error.TestExpectedNonNull;
    try expect(i.equal(int4));
}

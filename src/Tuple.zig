const Tuple = @This();

const std = @import("std");
const float = @import("float.zig");
const expect = std.testing.expect;
const expectEqual = std.testing.expectEqual;
const assert = std.debug.assert;

x: f64,
y: f64,
z: f64,
w: f64, // 0 = direction, 1 = point

pub fn init(x: f64, y: f64, z: f64, w: f64) Tuple {
    return Tuple{ .x = x, .y = y, .z = z, .w = w };
}

pub fn point(x: f64, y: f64, z: f64) Tuple {
    return Tuple{ .x = x, .y = y, .z = z, .w = 1.0 };
}

pub fn vector(x: f64, y: f64, z: f64) Tuple {
    return Tuple{ .x = x, .y = y, .z = z, .w = 0.0 };
}

pub fn isPoint(self: Tuple) bool {
    return float.equal(self.w, 1.0);
}

pub fn isVector(self: Tuple) bool {
    return float.equal(self.w, 0.0);
}

pub fn add(self: Tuple, tuple: Tuple) Tuple {
    return Tuple{ .x = self.x + tuple.x, .y = self.y + tuple.y, .z = self.z + tuple.z, .w = self.w + tuple.w };
}

pub fn subtract(self: Tuple, tuple: Tuple) Tuple {
    return Tuple{ .x = self.x - tuple.x, .y = self.y - tuple.y, .z = self.z - tuple.z, .w = self.w - tuple.w };
}

pub fn equal(self: Tuple, tuple: Tuple) bool {
    return float.equal(self.x, tuple.x) and float.equal(self.y, tuple.y) and float.equal(self.z, tuple.z) and float.equal(self.w, tuple.w);
}

pub fn negate(self: Tuple) Tuple {
    return Tuple{ .x = -self.x, .y = -self.y, .z = -self.z, .w = -self.w };
}

pub fn multiplyByScalar(self: Tuple, a: f64) Tuple {
    return Tuple{ .x = a * self.x, .y = a * self.y, .z = a * self.z, .w = a * self.w };
}

pub fn divideByScalar(self: Tuple, a: f64) Tuple {
    return Tuple{ .x = self.x / a, .y = self.y / a, .z = self.z / a, .w = self.w / a };
}

pub fn magnitude(self: Tuple) f64 {
    return std.math.sqrt(self.x * self.x + self.y * self.y + self.z * self.z + self.w * self.w);
}

pub fn normalize(self: Tuple) Tuple {
    const mag = self.magnitude();
    return Tuple{ .x = self.x / mag, .y = self.y / mag, .z = self.z / mag, .w = self.w / mag };
}

pub fn dot(self: Tuple, other: Tuple) f64 {
    return self.x * other.x +
        self.y * other.y +
        self.z * other.z + self.w * other.w;
}

pub fn cross(self: Tuple, other: Tuple) Tuple {
    assert(self.isVector());
    assert(other.isVector());
    return Tuple.vector(self.y * other.z - self.z * other.y, self.z * other.x - self.x * other.z, self.x * other.y - self.y * other.x);
}

// pub fn clone(self: Tuple) Tuple {
//     return Tuple{ .x = self.x, .y = self.y, .z = self.z, .w = self.w };
// }

pub fn reflect(self: Tuple, normal: Tuple) Tuple {
    return self.subtract(normal.multiplyByScalar(2 * self.dot(normal)));
}

test "A tuple with w=1.0 is a point" {
    const a = Tuple.init(4.3, -4.2, 3.1, 1.0);

    try expect(a.isPoint());
    try expect(!a.isVector());
}

test "A tuple with w=0 is a vector" {
    const a = Tuple.init(4.3, -4.2, 3.1, 0.0);

    try expect(!a.isPoint());
    try expect(a.isVector());
}

test "Adding two tuples" {
    const a1 = Tuple.init(3, -2, 5, 1);
    const a2 = Tuple.init(-2, 3, 1, 0);

    try expect(a1.add(a2).equal(Tuple.init(1, 1, 6, 1)));
}

test "Subtracting two points" {
    const p1 = Tuple.point(3, 2, 1);
    const p2 = Tuple.point(5, 6, 7);

    try expect(p1.subtract(p2).equal(Tuple.vector(-2, -4, -6)));
}

test "Subtracting a vector from a point" {
    const p = Tuple.point(3, 2, 1);
    const v = Tuple.vector(5, 6, 7);

    try expect(p.subtract(v).equal(Tuple.point(-2, -4, -6)));
}

test "Subtracting two vectors" {
    const v1 = Tuple.vector(3, 2, 1);
    const v2 = Tuple.vector(5, 6, 7);

    try expect(v1.subtract(v2).equal(Tuple.vector(-2, -4, -6)));
}

test "Subtracting a vector from the zero vector" {
    const zero = Tuple.vector(0, 0, 0);
    const v = Tuple.vector(1, -2, 3);

    try expect(zero.subtract(v).equal(Tuple.vector(-1, 2, -3)));
}

test "Negating a tuple" {
    const a = Tuple.init(1, -2, 3, -4);

    try expect(a.negate().equal(Tuple.init(-1, 2, -3, 4)));
}

test "Multiplying a tuple by a scalar" {
    const a = Tuple.init(1, -2, 3, -4);
    try expect(a.multiplyByScalar(3.5).equal(Tuple.init(3.5, -7, 10.5, -14)));
}

test "Multiplying a tuple by a fraction" {
    const a = Tuple.init(1, -2, 3, -4);
    try expect(a.multiplyByScalar(0.5).equal(Tuple.init(0.5, -1, 1.5, -2)));
}

test "Dividing a tuple by a scalar" {
    const a = Tuple.init(1, -2, 3, -4);
    try expect(a.divideByScalar(2).equal(Tuple.init(0.5, -1, 1.5, -2)));
}

test "Vector magnitude tests" {
    const v1 = Tuple.vector(1, 0, 0);
    try expect(float.equal(v1.magnitude(), 1));
    const v2 = Tuple.vector(0, 1, 0);
    try expect(float.equal(v2.magnitude(), 1));
    const v3 = Tuple.vector(0, 0, 1);
    try expect(float.equal(v3.magnitude(), 1));
    const v4 = Tuple.vector(1, 2, 3);
    try expect(float.equal(v4.magnitude(), @sqrt(14)));
    const v5 = Tuple.vector(-1, -2, -3);
    try expect(float.equal(v5.magnitude(), @sqrt(14)));
}

test "Normalizing vectors" {
    const v1 = Tuple.vector(4, 0, 0);
    try expect(v1.normalize().equal(Tuple.vector(1, 0, 0)));
    const v2 = Tuple.vector(1, 2, 3);
    try expect(v2.normalize().equal(Tuple.vector(0.26726, 0.53452, 0.80178)));
    const v3 = Tuple.vector(1, 2, 3);
    const norm = v3.normalize();
    try expect(float.equal(norm.magnitude(), 1));
}

test "The dot product of two tuples" {
    const a = Tuple.vector(1, 2, 3);
    const b = Tuple.vector(2, 3, 4);
    try expect(float.equal(a.dot(b), 20));
}

test "The cross product of two vectors" {
    const a = Tuple.vector(1, 2, 3);
    const b = Tuple.vector(2, 3, 4);
    try expect(a.cross(b).equal(Tuple.vector(-1, 2, -1)));
    try expect(b.cross(a).equal(Tuple.vector(1, -2, 1)));
}

test "Reflecting a vector off a slanted surface" {
    const v = Tuple.vector(0, -1, 0);
    const k: f64 = @sqrt(2.0) / 2.0;
    const n = Tuple.vector(k, k, 0);
    const r = v.reflect(n);
    try expect(r.equal(Tuple.vector(1, 0, 0)));
}

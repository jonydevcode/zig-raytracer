const std = @import("std");
const float = @import("float.zig");
const tuple = @import("tuple.zig");
const expect = std.testing.expect;
const expectEqual = std.testing.expectEqual;
const assert = std.debug.assert;
const Tuple = tuple.Tuple;

pub const Color = struct {
    tuple: Tuple,

    pub fn init(r: f64, g: f64, b: f64) Color {
        return Color{ .tuple = Tuple.init(r, g, b, 0) };
    }

    pub fn red(self: Color) f64 {
        return self.tuple.x;
    }

    pub fn green(self: Color) f64 {
        return self.tuple.y;
    }

    pub fn blue(self: Color) f64 {
        return self.tuple.z;
    }

    pub fn plus(self: Color, other: Color) Color {
        return Color{ .tuple = self.tuple.plus(other.tuple) };
    }

    pub fn minus(self: Color, other: Color) Color {
        return Color{ .tuple = self.tuple.minus(other.tuple) };
    }

    pub fn multiplyByScalar(self: Color, a: f64) Color {
        return Color{ .tuple = self.tuple.multiplyByScalar(a) };
    }

    pub fn multiplyHadamard(self: Color, other: Color) Color {
        return Color.init(self.red() * other.red(), self.green() * other.green(), self.blue() * other.blue());
    }

    pub fn equal(self: Color, other: Color) bool {
        return self.tuple.equal(other.tuple);
    }
};

test "Basic color manipulation" {
    const c1 = Color.init(0.9, 0.6, 0.75);
    const c2 = Color.init(0.7, 0.1, 0.25);
    try expect(c1.plus(c2).equal(Color.init(1.6, 0.7, 1.0)));

    const c3 = Color.init(0.9, 0.6, 0.75);
    const c4 = Color.init(0.7, 0.1, 0.25);
    try expect(c3.minus(c4).equal(Color.init(0.2, 0.5, 0.5)));

    const c5 = Color.init(0.2, 0.3, 0.4);
    try expect(c5.multiplyByScalar(2).equal(Color.init(0.4, 0.6, 0.8)));

    const c6 = Color.init(1, 0.2, 0.4);
    const c7 = Color.init(0.9, 1, 0.1);
    try expect(c6.multiplyHadamard(c7).equal(Color.init(0.9, 0.2, 0.04)));
}

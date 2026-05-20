const std = @import("std");
const rt = @import("raytracer");
const float = rt.float;
const tuple = rt.tuple;
const matrix = rt.matrix;
const expect = std.testing.expect;
const expectEqual = std.testing.expectEqual;
const assert = std.debug.assert;
const Tuple = tuple.Tuple;
const Matrix = matrix.Matrix;
const pi = std.math.pi;

pub fn main() !void {
    _ = rt;
    _ = Matrix;
    std.debug.print("Hello, worldx11!\n", .{});
}

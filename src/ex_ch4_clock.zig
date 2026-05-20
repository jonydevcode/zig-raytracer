const std = @import("std");
const Tuple = @import("Tuple.zig");
const Matrix = @import("Matrix.zig");
const Transformation = @import("Transformation.zig");
const expect = std.testing.expect;
const expectEqual = std.testing.expectEqual;
const assert = std.debug.assert;
const pi = std.math.pi;

pub fn main() !void {
    _ = Tuple;
    _ = Matrix;
    _ = Transformation;
    std.debug.print("Hello, world!\n", .{});
}

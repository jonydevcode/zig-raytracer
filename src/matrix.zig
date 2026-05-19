const std = @import("std");
const float = @import("float.zig");
const expect = std.testing.expect;
const expectEqual = std.testing.expectEqual;
const assert = std.debug.assert;

pub const Matrix = struct {
    values: [16]f64,
    rows: usize,
    cols: usize,

    pub fn init(comptime rows: usize, comptime cols: usize) Matrix {
        return Matrix{ .rows = rows, .cols = cols, .values = [_]u8{0} ** 16 };
    }

    pub fn initWithValues(comptime rows: usize, comptime cols: usize, values: [rows][cols]f64) Matrix {
        var m = Matrix{
            .rows = rows,
            .cols = cols,
            .values = [_]f64{0} ** 16,
        };

        for (values, 0..) |row, r| {
            for (row, 0..) |val, c| {
                m.set(r, c, val);
            }
        }
        return m;
    }

    pub fn set(self: *Matrix, row: usize, col: usize, val: f64) void {
        self.values[row * self.cols + col] = val;
    }

    pub fn get(self: *const Matrix, row: usize, col: usize) f64 {
        return self.values[row * self.cols + col];
    }

    pub fn equal(self: *const Matrix, other: *const Matrix) bool {
        if (self.rows != other.rows or self.cols != other.cols) return false;

        for (0..self.rows) |r| {
            for (0..self.cols) |c| {
                if (!float.equal(self.get(r, c), other.get(r, c))) return false;
            }
        }

        return true;
    }

    pub fn multiplyByMatrix(self: *const Matrix, other: *const Matrix) Matrix {
        const M = Matrix.init(self.rows, other.cols);
    }
};

test "Constructing and inspecting a 4x4 matrix" {
    const m = Matrix.initWithValues(4, 4, .{
        .{ 1, 2, 3, 4 },
        .{ 5.5, 6.5, 7.5, 8.5 },
        .{ 9, 10, 11, 12 },
        .{ 13.5, 14.5, 15.5, 16.5 },
    });
    try expect(float.equal(m.get(0, 0), 1));
    try expect(float.equal(m.get(1, 0), 5.5));
    try expect(float.equal(m.get(3, 2), 15.5));
}

test "A 2x2 matrix ought to be representable" {
    const m = Matrix.initWithValues(2, 2, .{
        .{ -3, 5 },
        .{ 1, -2 },
    });
    try expect(float.equal(m.get(0, 0), -3));
    try expect(float.equal(m.get(0, 1), 5));
    try expect(float.equal(m.get(1, 0), 1));
}

test "A 3x3 matrix ought to be representable" {
    const m = Matrix.initWithValues(3, 3, .{
        .{ -3, 5, 0 },
        .{ 1, -2, 7 },
        .{ 0, 1, 1 },
    });
    try expect(float.equal(m.get(0, 0), -3));
    try expect(float.equal(m.get(1, 1), -2));
    try expect(float.equal(m.get(2, 2), 1));
}

test "Matrix equality with identical matrices" {
    const A = Matrix.initWithValues(4, 4, .{
        .{ 1, 2, 3, 4 },
        .{ 5, 6, 7, 8 },
        .{ 9, 8, 7, 6 },
        .{ 5, 4, 3, 2 },
    });
    const B = Matrix.initWithValues(4, 4, .{
        .{ 1, 2, 3, 4 },
        .{ 5, 6, 7, 8 },
        .{ 9, 8, 7, 6 },
        .{ 5, 4, 3, 2 },
    });

    try expect(A.equal(&B));
}

test "Matrix equality with different matrices" {
    const A = Matrix.initWithValues(4, 4, .{
        .{ 1, 2, 3, 4 },
        .{ 5, 6, 7, 8 },
        .{ 9, 8, 7, 6 },
        .{ 5, 4, 3, 2 },
    });
    const B = Matrix.initWithValues(4, 4, .{
        .{ 1, 2, 3, 4 },
        .{ 5, 6, 7, 8 },
        .{ 9, 8, 7, 6 },
        .{ 5, 4, 3, 0 },
    });

    try expect(!A.equal(&B));
}

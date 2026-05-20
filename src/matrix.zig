const std = @import("std");
const float = @import("float.zig");
const tuple = @import("tuple.zig");
const expect = std.testing.expect;
const expectEqual = std.testing.expectEqual;
const assert = std.debug.assert;
const Tuple = tuple.Tuple;

pub const MatrixError = error{
    NotInvertible,
};

pub const Matrix = struct {
    values: [16]f64,
    rows: usize,
    cols: usize,

    pub fn init(comptime rows: usize, comptime cols: usize) Matrix {
        return Matrix{ .rows = rows, .cols = cols, .values = [_]f64{0} ** 16 };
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

    pub fn initWithMatrix(src: *const Matrix) Matrix {
        var m: Matrix = undefined;
        switch (src.rows) {
            4 => m = Matrix.init(4, 4),
            3 => m = Matrix.init(3, 3),
            2 => m = Matrix.init(2, 2),
            else => unreachable,
        }

        for (0..src.rows) |r| {
            for (0..src.cols) |c| {
                m.set(r, c, src.get(r, c));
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

    pub fn multiplyBy4x4Matrix(self: *const Matrix, other: *const Matrix) Matrix {
        var M = Matrix.init(4, 4);

        for (0..M.rows) |r| {
            for (0..M.cols) |c| {
                M.set(r, c, self.get(r, 0) * other.get(0, c) +
                    self.get(r, 1) * other.get(1, c) +
                    self.get(r, 2) * other.get(2, c) +
                    self.get(r, 3) * other.get(3, c));
            }
        }
        return M;
    }

    pub fn multiplyByTuple(self: *const Matrix, other: Tuple) Tuple {
        var t: [4]f64 = undefined;

        for (0..self.rows) |r| {
            t[r] = self.get(r, 0) * other.x +
                self.get(r, 1) * other.y +
                self.get(r, 2) * other.z +
                self.get(r, 3) * other.w;
        }

        return Tuple.init(t[0], t[1], t[2], t[3]);
    }

    pub fn transpose(self: *const Matrix) Matrix {
        var M = Matrix.init(4, 4);

        for (0..M.rows) |r| {
            for (0..M.cols) |c| {
                M.set(r, c, self.get(c, r));
            }
        }

        return M;
    }

    pub fn determinant(self: *const Matrix) f64 {
        switch (self.rows) {
            2 => {
                const a = self.get(0, 0);
                const b = self.get(0, 1);
                const c = self.get(1, 0);
                const d = self.get(1, 1);

                return a * d - b * c;
            },
            3, 4 => {
                var det: f64 = 0;
                for (0..self.cols) |c| {
                    det += self.get(0, c) * self.cofactor(0, c);
                }
                return det;
            },
            else => unreachable,
        }
    }

    fn submatrix_transfer_helper(src: *const Matrix, dest: *Matrix, row: usize, col: usize) void {
        var dest_r: usize = 0;
        var dest_c: usize = 0;
        for (0..src.rows) |src_r| {
            if (src_r == row) continue;
            dest_c = 0;
            for (0..src.cols) |src_c| {
                if (src_c == col) continue;
                dest.set(dest_r, dest_c, src.get(src_r, src_c));
                dest_c += 1;
            }
            dest_r += 1;
        }
    }

    /// Returns a copy of the given matrix with the given row and column removed
    pub fn submatrix(self: *const Matrix, row: usize, col: usize) Matrix {
        var M: Matrix = undefined;
        switch (self.rows) {
            4 => {
                M = Matrix.init(3, 3);
            },
            3 => {
                M = Matrix.init(2, 2);
            },
            else => unreachable,
        }
        submatrix_transfer_helper(self, &M, row, col);
        return M;
    }

    // The minor of an element at row i and column j is the determinant of the sub-matrix at (i,j).
    pub fn minor(self: *const Matrix, row: usize, col: usize) f64 {
        const B = self.submatrix(row, col);
        return B.determinant();
    }

    pub fn cofactor(self: *const Matrix, row: usize, col: usize) f64 {
        const m = self.minor(row, col);
        if ((row + col) % 2 == 1) {
            return -m;
        } else {
            return m;
        }
    }

    pub fn isInvertible(self: *const Matrix) bool {
        return self.determinant() != 0;
    }

    pub fn inverse(self: *const Matrix) MatrixError!Matrix {
        if (float.equal(self.determinant(), 0)) return error.NotInvertible;

        var M2: Matrix = undefined;

        switch (self.rows) {
            4 => M2 = Matrix.init(4, 4),
            3 => M2 = Matrix.init(3, 3),
            2 => M2 = Matrix.init(2, 2),
            else => unreachable,
        }

        for (0..self.rows) |r| {
            for (0..self.cols) |c| {
                const cof = self.cofactor(r, c);
                M2.set(c, r, cof / self.determinant());
            }
        }

        return M2;
    }
};

pub const identity_matrix = Matrix.initWithValues(4, 4, .{
    .{ 1, 0, 0, 0 },
    .{ 0, 1, 0, 0 },
    .{ 0, 0, 1, 0 },
    .{ 0, 0, 0, 1 },
});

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

test "Multiplying two matrices" {
    const A = Matrix.initWithValues(4, 4, .{
        .{ 1, 2, 3, 4 },
        .{ 5, 6, 7, 8 },
        .{ 9, 8, 7, 6 },
        .{ 5, 4, 3, 2 },
    });
    const B = Matrix.initWithValues(4, 4, .{
        .{ -2, 1, 2, 3 },
        .{ 3, 2, 1, -1 },
        .{ 4, 3, 6, 5 },
        .{ 1, 2, 7, 8 },
    });
    const C = Matrix.initWithValues(4, 4, .{
        .{ 20, 22, 50, 48 },
        .{ 44, 54, 114, 108 },
        .{ 40, 58, 110, 102 },
        .{ 16, 26, 46, 42 },
    });
    try expect(A.multiplyBy4x4Matrix(&B).equal(&C));
}

test "A matrix multiplied by a tuple" {
    const A = Matrix.initWithValues(4, 4, .{
        .{ 1, 2, 3, 4 },
        .{ 2, 4, 4, 2 },
        .{ 8, 6, 4, 1 },
        .{ 0, 0, 0, 1 },
    });
    const b = Tuple.init(1, 2, 3, 1);
    try expect(A.multiplyByTuple(b).equal(Tuple.init(18, 24, 33, 1)));
}

test "Multiplying a matrix by the identity matrix" {
    const A = Matrix.initWithValues(4, 4, .{
        .{ 0, 1, 2, 4 },
        .{ 1, 2, 4, 8 },
        .{ 2, 4, 8, 16 },
        .{ 4, 8, 16, 32 },
    });
    try expect(A.multiplyBy4x4Matrix(&identity_matrix).equal(&A));
}

test "Transposing a matrix" {
    const A = Matrix.initWithValues(4, 4, .{
        .{ 0, 9, 3, 0 },
        .{ 9, 8, 0, 8 },
        .{ 1, 8, 5, 3 },
        .{ 0, 0, 5, 8 },
    });
    const B = Matrix.initWithValues(4, 4, .{
        .{ 0, 9, 1, 0 },
        .{ 9, 8, 8, 0 },
        .{ 3, 0, 5, 5 },
        .{ 0, 8, 3, 8 },
    });
    try expect(A.transpose().equal(&B));
}

test "Transposing the identity matrix" {
    try expect(identity_matrix.transpose().equal(&identity_matrix));
}

test "A submatrix of a 3x3 matrix is a 2x2 matrix" {
    const A = Matrix.initWithValues(3, 3, .{
        .{ 1, 5, 0 },
        .{ -3, 2, 7 },
        .{ 0, 6, -3 },
    });
    const B = Matrix.initWithValues(2, 2, .{
        .{ -3, 2 },
        .{ 0, 6 },
    });
    try expect(A.submatrix(0, 2).equal(&B));
}

test "A submatrix of a 4x4 matrix is a 3x3 matrix" {
    const A = Matrix.initWithValues(4, 4, .{
        .{ -6, 1, 1, 6 },
        .{ -8, 5, 8, 6 },
        .{ -1, 0, 8, 2 },
        .{ -7, 1, -1, 1 },
    });
    const B = Matrix.initWithValues(3, 3, .{
        .{ -6, 1, 6 },
        .{ -8, 8, 6 },
        .{ -7, -1, 1 },
    });
    try expect(A.submatrix(2, 1).equal(&B));
}

test "Calculating a minor of a 3x3 matrix" {
    const A = Matrix.initWithValues(3, 3, .{
        .{ 3, 5, 0 },
        .{ 2, -1, -7 },
        .{ 6, -1, 5 },
    });
    try expect(float.equal(A.minor(1, 0), 25));
}

test "Calculating a cofactor of a 3x3 matrix" {
    const A = Matrix.initWithValues(3, 3, .{
        .{ 3, 5, 0 },
        .{ 2, -1, -7 },
        .{ 6, -1, 5 },
    });
    try expect(float.equal(A.minor(0, 0), -12));
    try expect(float.equal(A.cofactor(0, 0), -12));
    try expect(float.equal(A.minor(1, 0), 25));
    try expect(float.equal(A.cofactor(1, 0), -25));
}

test "Calculating the determinant of a 3x3 matrix" {
    const A = Matrix.initWithValues(3, 3, .{
        .{ 1, 2, 6 },
        .{ -5, 8, -4 },
        .{ 2, 6, 4 },
    });
    try expect(float.equal(A.cofactor(0, 0), 56));
    try expect(float.equal(A.cofactor(0, 1), 12));
    try expect(float.equal(A.cofactor(0, 2), -46));
    try expect(float.equal(A.determinant(), -196));
}

test "Calculating the determinant of a 4x4 matrix" {
    const A = Matrix.initWithValues(4, 4, .{
        .{ -2, -8, 3, 5 },
        .{ -3, 1, 7, 3 },
        .{ 1, 2, -9, 6 },
        .{ -6, 7, 7, -9 },
    });
    try expect(float.equal(A.cofactor(0, 0), 690));
    try expect(float.equal(A.cofactor(0, 1), 447));
    try expect(float.equal(A.cofactor(0, 2), 210));
    try expect(float.equal(A.cofactor(0, 3), 51));
    try expect(float.equal(A.determinant(), -4071));
}

test "Testing matrix invertibility" {
    const A = Matrix.initWithValues(4, 4, .{ .{ 6, 4, 4, 4 }, .{ 5, 5, 7, 6 }, .{ 4, -9, 3, -7 }, .{ 9, 1, 7, -6 } });
    try expect(float.equal(A.determinant(), -2120));
    try expect(A.isInvertible());

    const B = Matrix.initWithValues(4, 4, .{
        .{ -4, 2, -2, -3 },
        .{ 9, 6, 2, 6 },
        .{ 0, -5, 1, -5 },
        .{ 0, 0, 0, 0 },
    });
    try expect(float.equal(B.determinant(), 0));
    try expect(!B.isInvertible());
}

test "Calculating the inverse of a matrix" {
    const A = Matrix.initWithValues(4, 4, .{
        .{ -5, 2, 6, -8 },
        .{ 1, -5, 1, 8 },
        .{ 7, 7, -6, -7 },
        .{ 1, -3, 7, 4 },
    });
    const B = try A.inverse();
    try expect(float.equal(A.determinant(), 532));
    try expect(float.equal(A.cofactor(2, 3), -160));
    try expect(float.equal(B.get(3, 2), -160.0 / 532.0));
    try expect(float.equal(A.cofactor(3, 2), 105));
    try expect(float.equal(B.get(2, 3), 105.0 / 532.0));

    const C = Matrix.initWithValues(4, 4, .{
        .{ 0.21805, 0.45113, 0.24060, -0.04511 },
        .{ -0.80827, -1.45677, -0.44361, 0.52068 },
        .{ -0.07895, -0.22368, -0.05263, 0.19737 },
        .{ -0.52256, -0.81391, -0.30075, 0.30639 },
    });
    try expect(B.equal(&C));
}

test "Multiplying a product by its inverse" {
    const A = Matrix.initWithValues(4, 4, .{
        .{ 3, -9, 7, 3 },
        .{ 3, -8, 2, -9 },
        .{ -4, 4, 4, 1 },
        .{ -6, 5, -1, 1 },
    });
    const B = Matrix.initWithValues(4, 4, .{
        .{ 8, 2, 2, 2 },
        .{ 3, -1, 7, 0 },
        .{ 7, 0, 5, 4 },
        .{ 6, -2, 0, 5 },
    });
    const C = A.multiplyBy4x4Matrix(&B);
    const B_inv = try B.inverse();
    try expect(C.multiplyBy4x4Matrix(&B_inv).equal(&A));
}

const std = @import("std");
const float = @import("float.zig");
const tuple = @import("tuple.zig");
const matrix = @import("matrix.zig");
const expect = std.testing.expect;
const expectEqual = std.testing.expectEqual;
const assert = std.debug.assert;
const Tuple = tuple.Tuple;
const Matrix = matrix.Matrix;
const pi = std.math.pi;

pub const Transformation = struct {
    transformation_matrix: Matrix,

    pub fn translation(x: f64, y: f64, z: f64) Transformation {
        var m = Matrix.initWithMatrix(&matrix.identity_matrix);
        m.set(0, 3, x);
        m.set(1, 3, y);
        m.set(2, 3, z);
        return Transformation{ .transformation_matrix = m };
    }

    pub fn inverse(t: *const Transformation) matrix.MatrixError!Transformation {
        const inv_mat = try t.transformation_matrix.inverse();
        return Transformation{ .transformation_matrix = inv_mat };
    }

    pub fn multiplyByTuple(self: *const Transformation, p: Tuple) Tuple {
        return self.transformation_matrix.multiplyByTuple(p);
    }

    pub fn multiplyByTransformation(self: *const Transformation, t: *const Transformation) Transformation {
        return Transformation{ .transformation_matrix = self.transformation_matrix.multiplyBy4x4Matrix(&t.transformation_matrix) };
    }

    pub fn then(self: *const Transformation, t: *const Transformation) Transformation {
        return t.multiplyByTransformation(self);
    }

    pub fn scaling(x: f64, y: f64, z: f64) Transformation {
        var m = Matrix.initWithMatrix(&matrix.identity_matrix);
        m.set(0, 0, x);
        m.set(1, 1, y);
        m.set(2, 2, z);
        return Transformation{ .transformation_matrix = m };
    }

    pub fn rotation_x(rad: f64) Transformation {
        var m = Matrix.initWithMatrix(&matrix.identity_matrix);
        m.set(1, 1, @cos(rad));
        m.set(1, 2, -@sin(rad));
        m.set(2, 1, @sin(rad));
        m.set(2, 2, @cos(rad));
        return Transformation{ .transformation_matrix = m };
    }

    pub fn rotation_y(rad: f64) Transformation {
        var m = Matrix.initWithMatrix(&matrix.identity_matrix);
        m.set(0, 0, @cos(rad));
        m.set(0, 2, @sin(rad));
        m.set(2, 0, -@sin(rad));
        m.set(2, 2, @cos(rad));
        return Transformation{ .transformation_matrix = m };
    }

    pub fn rotation_z(rad: f64) Transformation {
        var m = Matrix.initWithMatrix(&matrix.identity_matrix);
        m.set(0, 0, @cos(rad));
        m.set(0, 1, -@sin(rad));
        m.set(1, 1, @sin(rad));
        m.set(1, 1, @cos(rad));
        return Transformation{ .transformation_matrix = m };
    }

    pub fn shearing(x_y: f64, x_z: f64, y_x: f64, y_z: f64, z_x: f64, z_y: f64) Transformation {
        var m = Matrix.initWithMatrix(&matrix.identity_matrix);
        m.set(0, 1, x_y);
        m.set(0, 2, x_z);
        m.set(1, 0, y_x);
        m.set(1, 2, y_z);
        m.set(2, 0, z_x);
        m.set(2, 1, z_y);
        return Transformation{ .transformation_matrix = m };
    }
};

test "Multiplying by a translation matrix" {
    const transform = Transformation.translation(5, -3, 2);
    const p = Tuple.point(-3, 4, 5);
    const p2 = transform.multiplyByTuple(p);
    try expect(p2.isPoint());
    try expect(p2.equal(Tuple.point(2, 1, 7)));
}

test "Multiplying by the inverse of a translation matrix" {
    const transform = Transformation.translation(5, -3, 2);
    const inv = try transform.inverse();
    const p = Tuple.point(-3, 4, 5);
    const p2 = inv.multiplyByTuple(p);
    try expect(p2.isPoint());
    try expect(p2.equal(Tuple.point(-8, 7, 3)));
}

test "Translation does not affect vectors" {
    const transform = Transformation.translation(5, -3, 2);
    const v = Tuple.vector(-3, 4, 5);
    try expect(transform.multiplyByTuple(v).equal(v));
}

test "A scaling matrix applied to a point" {
    const transform = Transformation.scaling(2, 3, 4);
    const p = Tuple.point(-4, 6, 8);
    try expect(transform.multiplyByTuple(p).equal(Tuple.point(-8, 18, 32)));
}

test "A scaling matrix applied to a vector" {
    const transform = Transformation.scaling(2, 3, 4);
    const p = Tuple.vector(-4, 6, 8);
    try expect(transform.multiplyByTuple(p).equal(Tuple.vector(-8, 18, 32)));
}

test "Multiplying by the inverse of a scaling matrix" {
    const transform = Transformation.scaling(2, 3, 4);
    const inv = try transform.inverse();
    const v = Tuple.vector(-4, 6, 8);
    try expect(inv.multiplyByTuple(v).equal(Tuple.vector(-2, 2, 2)));
}

test "Reflection is scaling by a negative value" {
    const transform = Transformation.scaling(-1, 1, 1);
    const p = Tuple.point(2, 3, 4);
    try expect(transform.multiplyByTuple(p).equal(Tuple.point(-2, 3, 4)));
}

test "Rotating a point around the x axis" {
    const p = Tuple.point(0, 1, 0);
    const half_quarter = Transformation.rotation_x(pi / 4.0);
    const full_quarter = Transformation.rotation_x(pi / 2.0);
    try expect(half_quarter.multiplyByTuple(p).equal(Tuple.point(0, @sqrt(2.0) / 2.0, @sqrt(2.0) / 2.0)));
    try expect(full_quarter.multiplyByTuple(p).equal(Tuple.point(0, 0, 1)));
}

test "Rotating a point around the y axis" {
    const p = Tuple.point(0, 0, 1);
    const half_quarter = Transformation.rotation_y(pi / 4.0);
    const full_quarter = Transformation.rotation_y(pi / 2.0);
    try expect(half_quarter.multiplyByTuple(p).equal(Tuple.point(@sqrt(2.0) / 2.0, 0, @sqrt(2.0) / 2.0)));
    try expect(full_quarter.multiplyByTuple(p).equal(Tuple.point(1, 0, 0)));
}

test "Rotating a point around the z axis" {
    const p = Tuple.point(0, 1, 0);
    const half_quarter = Transformation.rotation_z(pi / 4.0);
    const full_quarter = Transformation.rotation_z(pi / 2.0);
    try expect(half_quarter.multiplyByTuple(p).equal(Tuple.point(-@sqrt(2.0) / 2.0, @sqrt(2.0) / 2.0, 0)));
    try expect(full_quarter.multiplyByTuple(p).equal(Tuple.point(-1, 0, 0)));
}

test "Shearing" {
    const t1 = Transformation.shearing(1, 0, 0, 0, 0, 0);
    const p1 = Tuple.point(2, 3, 4);
    try expect(t1.multiplyByTuple(p1).equal(Tuple.point(5, 3, 4)));

    const t2 = Transformation.shearing(0, 1, 0, 0, 0, 0);
    const p2 = Tuple.point(2, 3, 4);
    try expect(t2.multiplyByTuple(p2).equal(Tuple.point(6, 3, 4)));

    const t3 = Transformation.shearing(0, 0, 1, 0, 0, 0);
    const p3 = Tuple.point(2, 3, 4);
    try expect(t3.multiplyByTuple(p3).equal(Tuple.point(2, 5, 4)));

    const t4 = Transformation.shearing(0, 0, 0, 1, 0, 0);
    const p4 = Tuple.point(2, 3, 4);
    try expect(t4.multiplyByTuple(p4).equal(Tuple.point(2, 7, 4)));

    const t5 = Transformation.shearing(0, 0, 0, 0, 1, 0);
    const p5 = Tuple.point(2, 3, 4);
    try expect(t5.multiplyByTuple(p5).equal(Tuple.point(2, 3, 6)));

    const t6 = Transformation.shearing(0, 0, 0, 0, 0, 1);
    const p6 = Tuple.point(2, 3, 4);
    try expect(t6.multiplyByTuple(p6).equal(Tuple.point(2, 3, 7)));
}

test "Individual transformations are applied in sequence" {
    const p = Tuple.point(1, 0, 1);
    const A = Transformation.rotation_x(pi / 2.0);
    const B = Transformation.scaling(5, 5, 5);
    const C = Transformation.translation(10, 5, 7);

    const p2 = A.multiplyByTuple(p);
    try expect(p2.equal(Tuple.point(1, -1, 0)));

    const p3 = B.multiplyByTuple(p2);
    try expect(p3.equal(Tuple.point(5, -5, 0)));

    const p4 = C.multiplyByTuple(p3);
    try expect(p4.equal(Tuple.point(15, 0, 7)));
}

test "Chained transformations must be applied in reverse order" {
    const p = Tuple.point(1, 0, 1);
    const A = Transformation.rotation_x(pi / 2.0);
    const B = Transformation.scaling(5, 5, 5);
    const C = Transformation.translation(10, 5, 7);
    const T = A.then(&B).then(&C); // equivalent to C * B * A
    try expect(T.multiplyByTuple(p).equal(Tuple.point(15, 0, 7)));
}

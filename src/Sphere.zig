const Sphere = @This();

const std = @import("std");
const float = @import("float.zig");
const Tuple = @import("Tuple.zig");
const Intersection = @import("Intersection.zig");
const Ray = @import("Ray.zig");
const Matrix = @import("Matrix.zig");
const Transformation = @import("Transformation.zig");
const Material = @import("Material.zig");
const expect = std.testing.expect;
const expectEqual = std.testing.expectEqual;
const assert = std.debug.assert;

id: usize = 0,
origin: Tuple,
transform: *const Transformation = &Transformation.identity_transformation,
material: Material = Material.init(),

pub fn init(id: usize) Sphere {
    return Sphere{
        .id = id,
        .origin = Tuple.point(0, 0, 0),
    };
}

pub fn intersect(self: *const Sphere, ray: *const Ray) Intersection.Batch {
    const t_inv = self.transform.inverse() catch unreachable;
    const ray2 = ray.transform(&t_inv);
    const sphere_to_ray = ray2.origin.subtract(self.origin);
    assert(sphere_to_ray.isVector());
    const a = ray2.direction.dot(ray2.direction);
    const b = ray2.direction.dot(sphere_to_ray) * 2;
    const c = sphere_to_ray.dot(sphere_to_ray) - 1;
    const discriminant = b * b - 4 * a * c;
    if (discriminant < 0) {
        return Intersection.Batch{};
    }
    const t1 = (-b - @sqrt(discriminant)) / (2 * a);
    const t2 = (-b + @sqrt(discriminant)) / (2 * a);
    var batch = Intersection.Batch{};
    batch.append(Intersection{ .t = t1, .object = self });
    batch.append(Intersection{ .t = t2, .object = self });
    return batch;
}

pub fn setTransform(self: *Sphere, t: *const Transformation) void {
    self.transform = t;
}

pub fn normal_at(self: *const Sphere, p: Tuple) Tuple {
    const t_inv = self.transform.inverse() catch unreachable;
    const object_point = t_inv.multiplyByTuple(p);
    const object_normal = object_point.subtract(Tuple.point(0, 0, 0));
    var world_normal = t_inv.transformation_matrix.transpose().multiplyByTuple(object_normal);
    world_normal.w = 0;
    return world_normal.normalize();
}

test "A ray intersects a sphere at two points" {
    const r = Ray.init(Tuple.point(0, 0, -5), Tuple.vector(0, 0, 1));
    const s = Sphere.init(1);
    const xs = s.intersect(&r);
    try expectEqual(xs.len, 2);
    try expect(float.equal(xs.items[0].t, 4.0));
    try expect(float.equal(xs.items[1].t, 6.0));
}

test "A ray intersects a sphere at a tangent" {
    const r = Ray.init(Tuple.point(0, 1, -5), Tuple.vector(0, 0, 1));
    const s = Sphere.init(1);
    const xs = s.intersect(&r);
    try expectEqual(xs.len, 2);
    try expect(float.equal(xs.items[0].t, 5.0));
    try expect(float.equal(xs.items[1].t, 5.0));
}

test "A ray misses a sphere" {
    const r = Ray.init(Tuple.point(0, 2, -5), Tuple.vector(0, 0, 1));
    const s = Sphere.init(1);
    const xs = s.intersect(&r);
    try expectEqual(xs.len, 0);
}

test "A ray originates inside a sphere" {
    const r = Ray.init(Tuple.point(0, 0, 0), Tuple.vector(0, 0, 1));
    const s = Sphere.init(1);
    const xs = s.intersect(&r);
    try expectEqual(xs.len, 2);
    try expect(float.equal(xs.items[0].t, -1.0));
    try expect(float.equal(xs.items[1].t, 1.0));
}

test "A sphere is behind a ray" {
    const r = Ray.init(Tuple.point(0, 0, 5), Tuple.vector(0, 0, 1));
    const s = Sphere.init(1);
    const xs = s.intersect(&r);
    try expectEqual(xs.len, 2);
    try expect(float.equal(xs.items[0].t, -6.0));
    try expect(float.equal(xs.items[1].t, -4.0));
}

test "Intersect sets the object on the intersection" {
    const r = Ray.init(Tuple.point(0, 0, -5), Tuple.vector(0, 0, 1));
    const s = Sphere.init(1);
    const xs = s.intersect(&r);
    try expectEqual(xs.len, 2);
    try expectEqual(xs.items[0].object, &s);
    try expectEqual(xs.items[1].object, &s);
}

test "A sphere's default transformation" {
    const s = Sphere.init(0);
    try expect(s.transform.transformation_matrix.equal(&Matrix.identity_matrix));
}

test "Changing a sphere's transformation" {
    var s = Sphere.init(0);
    const t = Transformation.translation(2, 3, 4);
    s.setTransform(&t);
    try expect(s.transform.transformation_matrix.equal(&t.transformation_matrix));
}

test "Intersecting a scaled sphere with a ray" {
    const r = Ray.init(Tuple.point(0, 0, -5), Tuple.vector(0, 0, 1));
    var s = Sphere.init(0);
    s.setTransform(&Transformation.scaling(2, 2, 2));
    const xs = s.intersect(&r);
    try expectEqual(xs.len, 2);
    try expect(float.equal(xs.items[0].t, 3));
    try expect(float.equal(xs.items[1].t, 7));
}

test "Intersecting a translated sphere with a ray" {
    const r = Ray.init(Tuple.point(0, 0, -5), Tuple.vector(0, 0, 1));
    var s = Sphere.init(0);
    s.setTransform(&Transformation.translation(5, 0, 0));
    const xs = s.intersect(&r);
    try expectEqual(xs.len, 0);
}

test "Sphere normals" {
    const s = Sphere.init(0);
    const n1 = s.normal_at(Tuple.point(1, 0, 0));
    try expect(n1.equal(Tuple.vector(1, 0, 0)));
    const n2 = s.normal_at(Tuple.point(0, 1, 0));
    try expect(n2.equal(Tuple.vector(0, 1, 0)));
    const n3 = s.normal_at(Tuple.point(0, 0, 1));
    try expect(n3.equal(Tuple.vector(0, 0, 1)));
    const k: f64 = @sqrt(3.0) / 3.0;
    const n4 = s.normal_at(Tuple.point(k, k, k));
    try expect(n4.equal(Tuple.vector(k, k, k)));
}

test "The normal is a normalized vector" {
    const s = Sphere.init(0);
    const k: f64 = @sqrt(3.0) / 3.0;
    const n = s.normal_at(Tuple.point(k, k, k));
    try expect(n.equal(n.normalize()));
}

test "A sphere may be assigned a material" {
    var s = Sphere.init(0);
    var m = Material.init();
    m.ambient = 1;
    s.material = m;
    try expect(s.material.equal(m));
}

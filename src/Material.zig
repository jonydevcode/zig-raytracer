const Material = @This();

const std = @import("std");
const float = @import("float.zig");
const Tuple = @import("Tuple.zig");
const Sphere = @import("Sphere.zig");
const Color = @import("Color.zig");
const Intersection = @import("Intersection.zig");
const IntersectionList = @import("IntersectionList.zig");
const Transformation = @import("Transformation.zig");
const Light = @import("Light.zig");
const expect = std.testing.expect;
const expectEqual = std.testing.expectEqual;
const assert = std.debug.assert;

color: Color,
ambient: f64,
diffuse: f64,
specular: f64,
shininess: f64,

pub fn init() Material {
    return Material{ .color = Color.init(1, 1, 1), .ambient = 0.1, .diffuse = 0.9, .specular = 0.9, .shininess = 200.0 };
}

pub fn equal(self: Material, other: Material) bool {
    return self.color.equal(other.color) and
        float.equal(self.ambient, other.ambient) and
        float.equal(self.diffuse, other.diffuse) and
        float.equal(self.specular, other.specular) and
        float.equal(self.shininess, other.shininess);
}

pub fn lighting(self: Material, light: Light, point: Tuple, eyev: Tuple, normalv: Tuple) Color {
    const effective_color = self.color.multiplyHadamard(light.intensity);
    const lightv = light.position.subtract(point).normalize();
    const ambient = effective_color.multiplyByScalar(self.ambient);
    const light_dot_normal = lightv.dot(normalv);

    var diffuse: Color = undefined;
    var specular: Color = undefined;
    if (light_dot_normal < 0) {
        diffuse = Color.black;
        specular = Color.black;
    } else {
        diffuse = effective_color.multiplyByScalar(self.diffuse * light_dot_normal);
        const reflectv = lightv.multiplyByScalar(-1).reflect(normalv);
        const reflect_dot_eye = reflectv.dot(eyev);

        if (reflect_dot_eye <= 0) {
            specular = Color.black;
        } else {
            const factor = std.math.pow(f64, reflect_dot_eye, self.shininess);
            specular = light.intensity.multiplyByScalar(self.specular * factor);
        }
    }
    return ambient.plus(diffuse).plus(specular);
}

test "Lighting with the eye between the light and the surface" {
    const m = Material.init();
    const position = Tuple.point(0, 0, 0);
    const eyev = Tuple.vector(0, 0, -1);
    const normalv = Tuple.vector(0, 0, -1);
    const light = Light.point_light(Tuple.point(0, 0, -10), Color.init(1, 1, 1));
    const result = m.lighting(light, position, eyev, normalv);
    try expect(result.equal(Color.init(1.9, 1.9, 1.9)));
}

test "Lighting with the eye between light and surface, eye offset 45deg" {
    const m = Material.init();
    const position = Tuple.point(0, 0, 0);
    // const k = @as(f64, @sqrt(2) / 2.0);
    const eyev = Tuple.vector(0, @sqrt(2.0) / 2.0, -@sqrt(2.0) / 2.0);
    const normalv = Tuple.vector(0, 0, -1);
    const light = Light.point_light(Tuple.point(0, 0, -10), Color.init(1, 1, 1));
    const result = m.lighting(light, position, eyev, normalv);
    try expect(result.equal(Color.init(1.0, 1.0, 1.0)));
}

test "Lighting with eye opposite surface, light offset 45deg" {
    const m = Material.init();
    const position = Tuple.point(0, 0, 0);
    const eyev = Tuple.vector(0, 0, -1);
    const normalv = Tuple.vector(0, 0, -1);
    const light = Light.point_light(Tuple.point(0, 10, -10), Color.init(1, 1, 1));
    const result = m.lighting(light, position, eyev, normalv);
    try expect(result.equal(Color.init(0.7364, 0.7364, 0.7364)));
}

test "Lighting with eye in the path of the reflection vector" {
    const m = Material.init();
    const position = Tuple.point(0, 0, 0);
    const eyev = Tuple.vector(0, -@sqrt(2.0) / 2.0, -@sqrt(2.0) / 2.0);
    const normalv = Tuple.vector(0, 0, -1);
    const light = Light.point_light(Tuple.point(0, 10, -10), Color.init(1, 1, 1));
    const result = m.lighting(light, position, eyev, normalv);
    try expect(result.equal(Color.init(1.6364, 1.6364, 1.6364)));
}

test "Lighting with the light behind the surface" {
    const m = Material.init();
    const position = Tuple.point(0, 0, 0);
    const eyev = Tuple.vector(0, 0, -1);
    const normalv = Tuple.vector(0, 0, -1);
    const light = Light.point_light(Tuple.point(0, 0, 10), Color.init(1, 1, 1));
    const result = m.lighting(light, position, eyev, normalv);
    try expect(result.equal(Color.init(0.1, 0.1, 0.1)));
}

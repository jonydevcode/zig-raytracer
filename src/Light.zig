const Light = @This();

const std = @import("std");
const float = @import("float.zig");
const Tuple = @import("Tuple.zig");
const Sphere = @import("Sphere.zig");
const Color = @import("Color.zig");
const Intersection = @import("Intersection.zig");
const IntersectionList = @import("IntersectionList.zig");
const Transformation = @import("Transformation.zig");
const Material = @import("Material.zig");
const expect = std.testing.expect;
const expectEqual = std.testing.expectEqual;
const assert = std.debug.assert;

intensity: Color,
position: Tuple,

pub fn point_light(position: Tuple, intensity: Color) Light {
    return Light{
        .intensity = intensity,
        .position = position,
    };
}

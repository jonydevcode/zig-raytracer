pub const float = @import("float.zig");
pub const Canvas = @import("Canvas.zig");
pub const Color = @import("Color.zig");
pub const Tuple = @import("Tuple.zig");
pub const Matrix = @import("Matrix.zig");
pub const Transformation = @import("Transformation.zig");
pub const Ray = @import("Ray.zig");
pub const Sphere = @import("Sphere.zig");
pub const Intersection = @import("Intersection.zig");
pub const IntersectioList = @import("IntersectionList.zig");

test {
    _ = @import("Canvas.zig");
    _ = @import("Color.zig");
    _ = @import("float.zig");
    _ = @import("Tuple.zig");
    _ = @import("Matrix.zig");
    _ = @import("Transformation.zig");
    _ = @import("Ray.zig");
    _ = @import("Sphere.zig");
    _ = @import("Intersection.zig");
    _ = @import("IntersectionList.zig");
}

pub const float = @import("float.zig");
pub const Canvas = @import("canvas.zig");
pub const Color = @import("color.zig");
pub const Tuple = @import("tuple.zig");
pub const Matrix = @import("matrix.zig");
pub const Transformation = @import("transformation.zig");

test {
    _ = @import("canvas.zig");
    _ = @import("color.zig");
    _ = @import("float.zig");
    _ = @import("tuple.zig");
    _ = @import("matrix.zig");
    _ = @import("transformation.zig");
}

const std = @import("std");
const color = @import("color.zig");
const expect = std.testing.expect;
const expectEqual = std.testing.expectEqual;
const assert = std.debug.assert;
const Color = color.Color;

pub const Canvas = struct {
    width: usize,
    height: usize,
    pixels: []Color,
    allocator: std.mem.Allocator,

    pub fn init(allocator: std.mem.Allocator, width: usize, height: usize) !Canvas {
        const len = width * height;
        const pixels = try allocator.alloc(Color, len);
        @memset(pixels, Color.init(0, 0, 0));

        return Canvas{ .width = width, .height = height, .pixels = pixels, .allocator = allocator };
    }

    pub fn deinit(self: *Canvas) void {
        self.allocator.free(self.pixels);
        self.* = undefined;
    }

    pub fn writePixel(self: *Canvas, x: usize, y: usize, c: Color) void {
        self.pixels[y * self.width + x] = c;
    }

    pub fn pixelAt(self: *const Canvas, x: usize, y: usize) Color {
        return self.pixels[y * self.width + x];
    }
};

test "Creating a canvas" {
    var c = try Canvas.init(std.testing.allocator, 10, 20);
    defer c.deinit();
    try expectEqual(c.width, 10);
    try expectEqual(c.height, 20);

    const black = Color.init(0, 0, 0);
    for (c.pixels) |p| {
        try expect(p.equal(black));
    }
}

test "Writing pixels to a canvas" {
    var c = try Canvas.init(std.testing.allocator, 10, 20);
    defer c.deinit();

    const red = Color.init(1, 0, 0);
    c.writePixel(2, 3, red);
    try expect(c.pixelAt(2, 3).equal(red));
}

const std = @import("std");
const color = @import("color.zig");
const expect = std.testing.expect;
const expectEqual = std.testing.expectEqual;
const assert = std.debug.assert;
const Color = color.Color;

fn colorClamp(c: f64) u8 {
    const clamped = @max(@min(c * 255.0, 255.0), 0.0);
    return @intFromFloat(clamped);
}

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

    pub fn toPPM(self: *const Canvas, buf: []u8) ![]u8 {
        var writer = std.Io.Writer.fixed(buf);
        try writer.print("P3\n{} {}\n255\n", .{ self.width, self.height });

        for (0..self.height) |y| {
            var line: [255]u8 = undefined;
            var line_writer = std.Io.Writer.fixed(&line);
            for (0..self.width) |x| {
                var tempbuf: [32]u8 = undefined;
                const c = self.pixelAt(x, y);
                const r: u8 = colorClamp(c.red());
                const g: u8 = colorClamp(c.green());
                const b: u8 = colorClamp(c.blue());
                const written = try std.fmt.bufPrint(&tempbuf, "{} {} {}", .{ r, g, b });
                if (written.len + line_writer.end > 70) {
                    // total line length would exceed 70, need to go to new line
                    try writer.print("{s}\n", .{line[0..line_writer.end]});
                    line_writer.end = 0;
                }
                if (line_writer.end > 0) {
                    try line_writer.writeByte(' ');
                }
                try line_writer.writeAll(written);
            }
            try writer.print("{s}\n", .{line[0..line_writer.end]});
        }

        return buf[0..writer.end];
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

test "PPM test" {
    var c = try Canvas.init(std.testing.allocator, 10, 2);
    defer c.deinit();

    const p = Color.init(1, 0.8, 0.6);
    for (0..10) |x| {
        for (0..2) |y| {
            c.writePixel(x, y, p);
        }
    }
    c.writePixel(5, 0, Color.init(0, 0, 0));
    c.writePixel(5, 1, Color.init(0, 0, 0));

    var buf: [1024]u8 = undefined;
    const ppm = try c.toPPM(&buf);

    // std.debug.print("{s}\n", .{ppm});

    try expect(std.mem.startsWith(u8, ppm,
        \\P3
        \\10 2
        \\255
    ));
}

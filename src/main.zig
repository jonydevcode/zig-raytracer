const std = @import("std");
const raytracer = @import("raytracer");

pub fn main(init: std.process.Init) !void {
    _ = raytracer;
    try std.Io.File.stdout().writeStreamingAll(init.io, "Hello, World!\n");
}

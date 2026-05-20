const IntersectionList = @This();

const std = @import("std");
const Intersection = @import("Intersection.zig");
const Sphere = @import("Sphere.zig");
const expect = std.testing.expect;
const expectEqual = std.testing.expectEqual;
const assert = std.debug.assert;

intersections: std.ArrayList(Intersection),

fn lessThanFn(_: void, a: Intersection, b: Intersection) bool {
    return a.t < b.t;
}

pub fn init() IntersectionList {
    return IntersectionList{
        .intersections = try std.ArrayList(Intersection).empty,
    };
}

pub fn initWith(allocator: std.mem.Allocator, intersections: []const Intersection) !IntersectionList {
    var list = IntersectionList{
        .intersections = try std.ArrayList(Intersection).initCapacity(allocator, intersections.len),
    };

    try list.intersections.appendSlice(allocator, intersections);

    std.mem.sortUnstable(Intersection, list.intersections.items, {}, lessThanFn);

    return list;
}

pub fn deinit(self: *IntersectionList, allocator: std.mem.Allocator) void {
    self.intersections.deinit(allocator);
}

pub fn items(self: *IntersectionList) []const Intersection {
    return self.intersections.items;
}

pub fn len(self: *IntersectionList) usize {
    return self.intersections.items.len;
}

pub fn append(self: *IntersectionList, allocator: std.mem.Allocator, item: Intersection) !void {
    try self.intersections.append(allocator, item);
    std.mem.sortUnstable(Intersection, self.intersections.items, {}, lessThanFn);
}

pub fn at(self: *IntersectionList, index: usize) Intersection {
    std.debug.assert(index < self.len());
    return self.intersections.items[index];
}

pub fn hit(self: *const IntersectionList) ?Intersection {
    for (self.intersections.items) |intersection| {
        if (intersection.t >= 0) return intersection;
    }
    return null;
}

test "Basic IntersectionList functionality" {
    const empty_slice = &[_]Intersection{};
    var empty_list = try IntersectionList.initWith(std.testing.allocator, empty_slice);
    defer empty_list.deinit(std.testing.allocator);

    try expectEqual(empty_list.len(), 0);

    const sphere1 = Sphere.initAtOrigin(0);
    const two_slice = &[_]Intersection{
        Intersection{
            .object = &sphere1,
            .t = 1.0,
        },
        Intersection{
            .object = &sphere1,
            .t = 3.0,
        },
    };
    var two_list = try IntersectionList.initWith(std.testing.allocator, two_slice);
    defer two_list.deinit(std.testing.allocator);
    try expectEqual(two_list.len(), 2);

    try two_list.append(std.testing.allocator, Intersection{ .object = &sphere1, .t = 4.0 });
    try expectEqual(two_list.len(), 3);
}

test "The hit, when all intersections have positive t" {
    const s = Sphere.initAtOrigin(0);
    const int1 = Intersection.init(1, &s);
    const int2 = Intersection.init(2, &s);
    var xs = try IntersectionList.initWith(std.testing.allocator, &[_]Intersection{ int1, int2 });
    defer xs.deinit(std.testing.allocator);
    const i = xs.hit() orelse return error.TestExpectedNonNull;
    try expect(i.equal(int1));
}

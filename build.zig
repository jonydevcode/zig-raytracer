const std = @import("std");

pub fn build(b: *std.Build) void {
    const target = b.standardTargetOptions(.{});
    const optimize = b.standardOptimizeOption(.{});

    const raytracer = b.addModule("raytracer", .{
        .root_source_file = b.path("src/root.zig"),
        .target = target,
        .optimize = optimize,
    });

    const exe = b.addExecutable(.{
        .name = "raytracer",
        .root_module = b.createModule(.{
            .root_source_file = b.path("src/main.zig"),
            .target = target,
            .optimize = optimize,
        }),
    });

    exe.root_module.addImport("raytracer", raytracer);

    b.installArtifact(exe);

    const run_exe = b.addRunArtifact(exe);
    const run_step = b.step("run", "Run the ray tracer");
    run_step.dependOn(&run_exe.step);

    const unit_tests = b.addTest(.{
        .root_module = b.createModule(.{
            .root_source_file = b.path("src/root.zig"),
            .target = target,
            .optimize = optimize,
        }),
    });

    const run_unit_tests = b.addRunArtifact(unit_tests);

    const test_step = b.step("test", "Run unit tests");
    test_step.dependOn(&run_unit_tests.step);

    const ch5_exe = b.addExecutable(.{
        .name = "ch5",
        .root_module = b.createModule(.{
            .root_source_file = b.path("src/ex_ch5_spherecast.zig"),
            .target = target,
            .optimize = optimize,
        }),
    });
    b.installArtifact(ch5_exe);

    const ch6_exe = b.addExecutable(.{
        .name = "ch6",
        .root_module = b.createModule(.{
            .root_source_file = b.path("src/ex_ch6_sphere3d.zig"),
            .target = target,
            .optimize = optimize,
        }),
    });
    b.installArtifact(ch6_exe);
}

const std = @import("std");
const builtin = @import("builtin");

const Build = std.Build;

comptime {
    const zig_version = builtin.zig_version;
    if (zig_version.major != 0 or zig_version.major == 0 and zig_version.minor != 15)
        @compileError("yap requires zig toolchain to be exactly 0.15.2");
}

pub fn build(b: *Build) void {
    const target = b.standardTargetOptions(.{});
    const optimize = b.standardOptimizeOption(.{});

    const mod = b.addModule("yap", .{
        .root_source_file = b.path("./yap.zig"),
        .target = target,
        .optimize = optimize,
    });

    const test_step = b.step("test", "Run all tests");
    const docs_step = b.step("docs", "Generate docs");

    const tests = b.addTest(.{ .root_module = mod });
    const run_tests = b.addRunArtifact(tests);
    test_step.dependOn(&run_tests.step);

    const install_docs = b.addInstallDirectory(.{
        .source_dir = tests.getEmittedDocs(),
        .install_dir = .prefix,
        .install_subdir = "docs",
    });
    docs_step.dependOn(&install_docs.step);

    // TODO: create step for examples
}

fn buildExample(b: *Build, mod: *Build.Module) []*Build.Step.Compile {
    _ = .{ b, mod };

    // TODO: create build logic for examples

    return &.{};
}

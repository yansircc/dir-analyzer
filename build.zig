const std = @import("std");

const BuildConfig = struct {
    name: []const u8,
    root_source: []const u8,
    description: []const u8,
};

const apps = [_]BuildConfig{
    .{
        .name = "dirsize",
        .root_source = "apps/dirsize/main.zig",
        .description = "Directory size analyzer with parallel processing",
    },
    .{
        .name = "appanalyzer",
        .root_source = "apps/appanalyzer/main.zig",
        .description = "macOS Applications analyzer and reporter",
    },
};

pub fn build(b: *std.Build) void {
    const target = b.standardTargetOptions(.{});
    const optimize = b.standardOptimizeOption(.{});

    const lib_module = b.addModule("lib", .{
        .root_source_file = b.path("src/lib.zig"),
    });

    for (apps) |app| {
        const exe = b.addExecutable(.{
            .name = app.name,
            .root_source_file = b.path(app.root_source),
            .target = target,
            .optimize = optimize,
        });
        
        exe.root_module.addImport("lib", lib_module);

        b.installArtifact(exe);

        const run_cmd = b.addRunArtifact(exe);
        run_cmd.step.dependOn(b.getInstallStep());

        if (b.args) |args| {
            run_cmd.addArgs(args);
        }

        const run_step_name = b.fmt("run-{s}", .{app.name});
        const run_step = b.step(run_step_name, app.description);
        run_step.dependOn(&run_cmd.step);
    }

    const test_step = b.step("test", "Run all unit tests");
    
    const core_tests = b.addTest(.{
        .root_source_file = b.path("src/core/scanner.zig"),
        .target = target,
        .optimize = optimize,
    });
    
    const run_core_tests = b.addRunArtifact(core_tests);
    test_step.dependOn(&run_core_tests.step);

    const fmt_step = b.step("fmt", "Format all source files");
    const fmt = b.addFmt(.{
        .paths = &.{
            "src",
            "apps",
            "build.zig",
        },
    });
    fmt_step.dependOn(&fmt.step);

    const clean_step = b.step("clean", "Remove build artifacts");
    clean_step.dependOn(&b.addRemoveDirTree(b.path("zig-cache")).step);
    clean_step.dependOn(&b.addRemoveDirTree(b.path("zig-out")).step);
}
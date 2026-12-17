const std = @import("std");

fn build_mkfs(b: *std.Build, libtinyfs: *std.Build.Step.Compile, target: std.Build.ResolvedTarget, optimize: std.builtin.Optimize, check_step: *std.Build.Step) void {
    const mkfs = b.addExecutable(.{
        .name = "mkfs.tinyfs",
        .root_module = b.createModule(.{
            .root_source_file = b.path("src/mkfs.tinyfs.zig"),
            .target = target,
            .optimize = optimize,
            // List of modules available for import in source files part of the
            // root module.
            .imports = &.{
                .{ .name = "tinyfs", .module = libtinyfs.root_module },
            },
        }),
    });

    mkfs.root_module.linkLibrary(libtinyfs);
    b.installArtifact(mkfs);

    check_step.dependOn(&mkfs.step);

    const run_step = b.step("run-mkfs", "Run the app");

    const run_cmd = b.addRunArtifact(mkfs);
    run_step.dependOn(&run_cmd.step);

    run_cmd.step.dependOn(b.getInstallStep());

    run_cmd.addPassthruArgs();
}

pub fn build(b: *std.Build) void {
    const target = b.standardTargetOptions(.{});
    const optimize = b.standardOptimizeOption(.{});

    const check_step = b.step("check", "For lsp");

    const libtinyfs = b.addLibrary(.{
        .name = "tinyfs",
        .root_module = b.createModule(.{
            .root_source_file = b.path("src/lib/root.zig"),
            .target = target,
            .optimize = optimize,
        }),
    });

    b.installArtifact(libtinyfs);

    build_mkfs(b, libtinyfs, target, optimize, check_step);

    const exe = b.addExecutable(.{
        .name = "tinyfs",
        .root_module = b.createModule(.{
            .root_source_file = b.path("src/main.zig"),
            .target = target,
            .optimize = optimize,
            // List of modules available for import in source files part of the
            // root module.
            .imports = &.{
                .{ .name = "tinyfs", .module = libtinyfs.root_module },
            },
        }),
    });

    exe.root_module.linkLibrary(libtinyfs);
    b.installArtifact(exe);

    check_step.dependOn(&exe.step);

    const run_step = b.step("run", "Run the app");

    const run_cmd = b.addRunArtifact(exe);
    run_step.dependOn(&run_cmd.step);

    run_cmd.step.dependOn(b.getInstallStep());

    run_cmd.addPassthruArgs();

    const mod_tests = b.addTest(.{
        .root_module = libtinyfs.root_module,
    });

    const run_mod_tests = b.addRunArtifact(mod_tests);

    const exe_tests = b.addTest(.{
        .root_module = exe.root_module,
    });

    const run_exe_tests = b.addRunArtifact(exe_tests);

    const test_step = b.step("test", "Run tests");
    test_step.dependOn(&run_mod_tests.step);
    test_step.dependOn(&run_exe_tests.step);
}

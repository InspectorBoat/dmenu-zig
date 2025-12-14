const std = @import("std");

pub fn build(b: *std.Build) void {
    const target = b.standardTargetOptions(.{});
    const optimize = b.standardOptimizeOption(.{});

    const dmenu_zig = b.addTranslateC(.{
        .root_source_file = b.path("c/dmenu.c"),
        .target = target,
        .optimize = optimize,
        .use_clang = true,
        .link_libc = true,
    });
    dmenu_zig.addIncludePath(.{ .cwd_relative = "/usr/local/include" });
    dmenu_zig.addIncludePath(.{ .cwd_relative = "/usr/include/x86_64-linux-none" });
    dmenu_zig.addIncludePath(.{ .cwd_relative = "/usr/include" });
    dmenu_zig.addIncludePath(.{ .cwd_relative = "/usr/include/freetype2" });

    const drw_zig = b.addTranslateC(.{
        .root_source_file = b.path("c/drw.c"),
        .target = target,
        .optimize = optimize,
        .use_clang = true,
        .link_libc = true,
    });
    drw_zig.addIncludePath(.{ .cwd_relative = "/usr/local/include" });
    drw_zig.addIncludePath(.{ .cwd_relative = "/usr/include/x86_64-linux-none" });
    drw_zig.addIncludePath(.{ .cwd_relative = "/usr/include" });
    drw_zig.addIncludePath(.{ .cwd_relative = "/usr/include/freetype2" });

    const util_zig = b.addTranslateC(.{
        .root_source_file = b.path("c/util.c"),
        .target = target,
        .optimize = optimize,
        .use_clang = true,
        .link_libc = true,
    });

    const install_dmenu_zig = b.addInstallFile(dmenu_zig.getOutput(), "translate/dmenu.zig");
    const install_drw_zig = b.addInstallFile(drw_zig.getOutput(), "translate/drw.zig");
    const install_util_zig = b.addInstallFile(util_zig.getOutput(), "translate/util.zig");

    const translate = b.step("translate", "translate util.c");
    translate.dependOn(&install_util_zig.step);
    translate.dependOn(&install_drw_zig.step);
    translate.dependOn(&install_dmenu_zig.step);

    const dmenu_zig_exe = b.addExecutable(.{
        .name = "dmenu",
        .root_module = b.createModule(.{
            .root_source_file = b.path("zig/dmenu.zig"),
            .target = target,
            .optimize = optimize,
            .link_libc = true,
        }),
    });

    const drw_zig_lib = b.addLibrary(.{
        .name = "drw",
        .root_module = b.createModule(.{
            .root_source_file = b.path("zig/drw.zig"),
            .target = target,
            .optimize = optimize,
            .link_libc = true,
        }),
    });

    const util_zig_lib = b.addLibrary(.{
        .name = "util",
        .root_module = b.createModule(.{
            .root_source_file = b.path("zig/util.zig"),
            .target = target,
            .optimize = optimize,
            .link_libc = true,
        }),
    });

    dmenu_zig_exe.linkLibrary(drw_zig_lib);
    dmenu_zig_exe.linkLibrary(util_zig_lib);
    dmenu_zig_exe.root_module.linkSystemLibrary("X11", .{});
    dmenu_zig_exe.root_module.linkSystemLibrary("Xinerama", .{});
    dmenu_zig_exe.root_module.linkSystemLibrary("fontconfig", .{});
    dmenu_zig_exe.root_module.linkSystemLibrary("Xft", .{});
    dmenu_zig_exe.root_module.addIncludePath(.{ .cwd_relative = "/usr/include/freetype2" });

    const install_dmenu_zig_exe = b.addInstallArtifact(dmenu_zig_exe, .{});
    const compile_dmenu_zig = b.step("compile", "compile translated dmenu.c");
    compile_dmenu_zig.dependOn(&install_dmenu_zig_exe.step);

    const run_dmenu_zig = b.addRunArtifact(dmenu_zig_exe);
    if (b.args) |args| run_dmenu_zig.addArgs(args);
    const run_dmenu_zig_step = b.step("run", "run dmenu-zig");
    run_dmenu_zig_step.dependOn(&run_dmenu_zig.step);
}

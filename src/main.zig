const std = @import("std");
const Io = std.Io;

const tinyfs = @import("tinyfs");

pub fn main(init: std.process.Init) !void {
    _ = init;
    var inode = tinyfs.Inode.new();
    std.debug.print("{f}\n", .{inode});
    const byt = try inode.to_byte();
    std.debug.print("{any}\n", .{byt});
    std.debug.print("{d}\n", .{byt.len});
    std.debug.print("\n\nNew data\n{f}\n", .{try tinyfs.Inode.from_byte(byt)});
}

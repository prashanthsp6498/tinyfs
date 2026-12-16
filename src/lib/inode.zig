const std = @import("std");

const Inode = @This();

pub const FileType = enum {
    File,
    Dir,
};

id: u32,
size: u32,
blocks: [10]u32,
used: bool,
created: u64,
modified: u64,
itype: FileType,

pub fn new() Inode {
    return Inode{
        .id = 1,
        .blocks = @splat(0),
        .size = 0,
        .used = false,
        .created = 0,
        .modified = 0,
        .itype = FileType.File,
    };
}

pub fn to_byte(self: *Inode) ![]u8 {
    // TODO: use std.mem.writeInt for consistent serialization crossplatform
    return std.mem.asBytes(self);
}

pub fn from_byte(byte_data: []const u8) !Inode {
    if (byte_data.len < @sizeOf(Inode))
        return error.BufferTooSmall;

    return std.mem.bytesToValue(Inode, byte_data);
}

pub fn format(self: @This(), writer: *std.Io.Writer) std.Io.Writer.Error!void {
    try writer.print("Inode info:\n", .{});
    try writer.print("id: {d}\n", .{self.id});
    try writer.print("blocks: {any}\n", .{self.blocks});
    try writer.print("size: {d}\n", .{self.size});
    try writer.print("used: {any}\n", .{self.used});
    try writer.print("created: {d}\n", .{self.created});
    try writer.print("modified: {d}\n", .{self.modified});
    try writer.print("type: {d}\n", .{self.itype});
    try writer.print("\nOther Info:\n", .{});
    try writer.print("size: {d}\n", .{@sizeOf(Inode)});
}

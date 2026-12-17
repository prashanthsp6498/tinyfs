const std = @import("std");
const builtin = @import("builtin");

const SuperBlock = @This();

inode_count: u32,
blocks_count: u32,
reserved_blocks_count: u32,
free_blocks_count: u32,
free_inodes_count: u32,
first_data_block: u32,
blocks_per_group: u32,
inodes_per_group: u32,
mount_time: u32,
write_time: u32,
mount_count: u32,
max_mount_count: u32,
magic: u16 = 0x6969,

pub fn create() SuperBlock {
    return SuperBlock{
        .inode_count = 1,
        .blocks_count = 1,
        .reserved_blocks_count = 1,
        .free_blocks_count = 1,
        .free_inodes_count = 1,
        .first_data_block = 1,
        .blocks_per_group = 1,
        .inodes_per_group = 1,
        .mount_time = 1,
        .write_time = 1,
        .mount_count = 1,
        .max_mount_count = 1,
        .magic = 1,
    };
}

fn writeIntField(buf: []u8, offset: *usize, value: anytype) void {
    const T = @TypeOf(value);
    const n = @sizeOf(T);
    std.mem.writeInt(T, buf[offset.*..][0..n], value, .little);
    offset.* += n;
}

fn readIntField(comptime T: type, buf: []const u8, offset: *usize) T {
    const n = @sizeOf(T);
    const val = std.mem.readInt(T, buf[offset.*..][0..n], .little);
    offset.* += n;
    return val;
}

pub fn to_byte(self: SuperBlock) [@sizeOf(SuperBlock)]u8 {
    var buf: [@sizeOf(SuperBlock)]u8 = undefined;

    var start: usize = 0;
    writeIntField(&buf, &start, self.inode_count);
    writeIntField(&buf, &start, self.blocks_count);
    writeIntField(&buf, &start, self.reserved_blocks_count);
    writeIntField(&buf, &start, self.free_blocks_count);
    writeIntField(&buf, &start, self.free_inodes_count);
    writeIntField(&buf, &start, self.first_data_block);
    writeIntField(&buf, &start, self.blocks_per_group);
    writeIntField(&buf, &start, self.inodes_per_group);
    writeIntField(&buf, &start, self.mount_time);
    writeIntField(&buf, &start, self.write_time);
    writeIntField(&buf, &start, self.mount_count);
    writeIntField(&buf, &start, self.max_mount_count);
    writeIntField(&buf, &start, self.magic);

    return buf;
}

fn to_bytee(self: SuperBlock) ![]u8 {
    // TODO: use std.mem.writeInt for consistent serialization crossplatform
    return std.mem.asBytes(&self);
}

pub fn from_byte(byte_data: []const u8) !SuperBlock {
    if (byte_data.len < @sizeOf(SuperBlock)) return error.BufferTooSmall;

    var offset: usize = 0;

    return .{
        .inode_count = readIntField(@FieldType(SuperBlock, "inode_count"), byte_data, &offset),
        .blocks_count = readIntField(@FieldType(SuperBlock, "blocks_count"), byte_data, &offset),
        .reserved_blocks_count = readIntField(@FieldType(SuperBlock, "reserved_blocks_count"), byte_data, &offset),
        .free_blocks_count = readIntField(@FieldType(SuperBlock, "free_blocks_count"), byte_data, &offset),
        .free_inodes_count = readIntField(@FieldType(SuperBlock, "free_inodes_count"), byte_data, &offset),
        .first_data_block = readIntField(@FieldType(SuperBlock, "first_data_block"), byte_data, &offset),
        .blocks_per_group = readIntField(@FieldType(SuperBlock, "blocks_per_group"), byte_data, &offset),
        .inodes_per_group = readIntField(@FieldType(SuperBlock, "inodes_per_group"), byte_data, &offset),
        .mount_time = readIntField(@FieldType(SuperBlock, "mount_time"), byte_data, &offset),
        .write_time = readIntField(@FieldType(SuperBlock, "write_time"), byte_data, &offset),
        .mount_count = readIntField(@FieldType(SuperBlock, "mount_count"), byte_data, &offset),
        .max_mount_count = readIntField(@FieldType(SuperBlock, "max_mount_count"), byte_data, &offset),
        .magic = readIntField(@FieldType(SuperBlock, "magic"), byte_data, &offset),
    };
}

pub fn format(self: @This(), writer: *std.Io.Writer) std.Io.Writer.Error!void {
    try writer.print("inode_count : {d}\n", .{self.inode_count});
    try writer.print("blocks_count : {d}\n", .{self.blocks_count});
    try writer.print("reserved_blocks_count : {d}\n", .{self.reserved_blocks_count});
    try writer.print("free_blocks_count : {d}\n", .{self.free_blocks_count});
    try writer.print("free_inodes_count : {d}\n", .{self.free_inodes_count});
    try writer.print("first_data_block : {d}\n", .{self.first_data_block});
    try writer.print("blocks_per_group : {d}\n", .{self.blocks_per_group});
    try writer.print("inodes_per_group : {d}\n", .{self.inodes_per_group});
    try writer.print("mount_time : {d}\n", .{self.mount_time});
    try writer.print("write_time : {d}\n", .{self.write_time});
    try writer.print("mount_count : {d}\n", .{self.mount_count});
    try writer.print("max_mount_count : {d}\n", .{self.max_mount_count});
    try writer.print("magic : {d}\n", .{self.magic});

    if (builtin.optimize == .debug) {
        try writer.print("\nDebug Info\n", .{});
        try writer.print("SuperBlock size : {d}\n", .{@sizeOf(SuperBlock)});
    }
}

test "Serialize -> Deserialize -> Serialize -> Compare" {
    const sb = SuperBlock.create();
    const b1 = sb.to_byte();
    const sb2 = try SuperBlock.from_byte(&b1);
    const b2 = sb2.to_byte();
    try std.testing.expectEqualDeep(b2, b1);
}

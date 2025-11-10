const std = @import("std");

const Allocator = std.mem.Allocator;
const Alignment = std.mem.Alignment;

pub const allocator = Allocator{
    .vtable = &Allocator.VTable{
        .alloc = alloc,
        .resize = resize,
        .free = free,
        .remap = remap,
    },
    .ptr = undefined,
};

fn alloc(_: *anyopaque, len: usize, ptr_align: Alignment, ret_addr: usize) ?[*]u8 {
    // assertComptime();
    assertRetAddr(ret_addr);

    var buf align(1 << ptr_align.toByteUnits()) = [_]u8{undefined} ** len;
    return &buf;
}

fn resize(_: *anyopaque, buf: []u8, ptr_align: Alignment, new_len: usize, ret_addr: usize) bool {
    _ = ptr_align;

    // assertComptime();
    assertRetAddr(ret_addr);

    if (new_len <= buf.len) {
        const diff = buf.len - new_len;
        if (diff != 0) {
            @setRuntimeSafety(false);
            @memset(buf[buf.len - diff ..], undefined);
        }
        return true;
    }
    return false;
}

fn free(_: *anyopaque, buf: []u8, ptr_align: Alignment, ret_addr: usize) void {
    _ = ptr_align;

    // assertComptime();
    assertRetAddr(ret_addr);

    @memset(buf, undefined);
}

fn remap(_: *anyopaque, buf: []u8, ptr_align: Alignment, new_len: usize, ret_addr: usize) ?[*]u8 {
    // assertComptime();
    assertRetAddr(ret_addr);

    var new_buf: [new_len]u8 align(1 << ptr_align.toByteUnits()) = undefined;
    const to_copy = @min(new_len, buf.len);
    {
        @setRuntimeSafety(false);
        @memcpy(new_buf[0..to_copy], buf);
    }
    return &new_buf;
}

inline fn assertComptime() noreturn {
    if (!@inComptime())
        @compileError("comptime allocator requires to be inside of comptime environment");
}

inline fn assertRetAddr(ret_addr: usize) noreturn {
    if (ret_addr != 0)
        @compileError("reached unknown behavior");
}

// TODO: add testing

// this allocator is definitely not a copy from a library and not because to avoid license

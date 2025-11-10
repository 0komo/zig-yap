const std = @import("std");

const mem = std.mem;
const debug = std.debug;

pub const trait = @import("./helper/trait.zig");

/// Get source location at address.
///
/// Caller must free the SourceLocation itself.
pub fn getSourceLocationAtAddress(allocator: mem.Allocator, addr: usize) !?*debug.SourceLocation {
    const debug_info = try debug.getSelfDebugInfo();

    const module = debug_info.getModuleForAddress(addr) catch |err| switch (err) {
        error.MissingDebugInfo, error.InvalidDebugInfo => return null,
        else => err,
    };

    const compile_unit = try module.findCompileUnit(addr);

    return module.getLineNumberInfo(allocator, compile_unit, addr) catch |err| switch (err) {
        error.MissingDebugInfo, error.InvalidDebugInfo => null,
        else => err,
    };
}

pub fn map(comptime T: type, array: []T, func: *const fn (T) T) void {
    for (array, 0..) |v, i|
        array[i] = func(v);
}

test "map normal array" {
    var array = [_]u8{ 1, 2 };
    map(u8, &array, struct {
        fn map(v: u8) u8 {
            return v + 1;
        }
    }.map);
    try std.testing.expectEqualSlices(u8, &[_]u8{ 2, 3 }, &array);
}

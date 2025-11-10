const std = @import("std");
const helper = @import("../helper.zig");
const comptime_allocator = @import("../comptime_allocator.zig").allocator;

const trait = helper.trait;
const Need = @import("./need.zig").Need;

target_field: []const u8,
type: ?type = null,
info: struct {
    name: []const u8,
    short_name: ?u8,
    need_args: Need,
    choices: []const []const u8,
    choices_type: type,
    count: Need,
},

const Self = @This();

pub fn forField(comptime field: []const u8) Self {
    return .{
        .target_field = field,
        .info = .{
            .name = field,
            .short_name = null,
            .need_args = .exactly(1),
            .choices = &.{},
            .choices_type = void,
            .count = .exactly(1),
        },
    };
}

pub fn name(comptime self: Self, comptime option_name: []const u8) Self {
    var new_self = self;
    new_self.info.name = option_name;
    return new_self;
}

pub fn short_name(comptime self: Self, comptime option_short_name: u8) Self {
    var new_self = self;
    new_self.info.short_name = option_short_name;
    return new_self;
}

pub fn args(comptime self: Self, comptime need: Need) Self {
    var new_self = self;
    new_self.info.need_args = need;
    return new_self;
}

pub fn choices(comptime self: Self, comptime option_choices: type) Self {
    var new_self = self;

    if (@typeInfo(option_choices) != .@"enum")
        @compileError("option_choices requires an enum type");

    const type_info = @typeInfo(option_choices).@"enum";
    var enum_choices = std.mem.zeroes([type_info.fields.len][]u8);

    inline for (type_info.fields, 0..) |field, i|
        enum_choices[i] = @constCast(field.name[0 .. field.name.len - 1]);

    new_self.info.choices = &enum_choices;
    new_self.info.choices_type = option_choices;
    return new_self;
}

pub fn count(comptime self: Self, comptime need: Need) Self {
    var new_self = self;
    new_self.info.count = need;
    return new_self;
}

test "OptionSpec.forField" {
    const option = Self.forField("bwah")
        .name("bwahhh")
        .short_name('b')
        .args(.anyNumber)
        .choices(enum { furry, femboy })
        .count(.inRange(0, 100));

    try std.testing.expectEqualStrings("bwah", option.target_field);
    try std.testing.expectEqualStrings("bwahhh", option.info.name);
}

// inline fn checkTupleOfBytes(xs: anytype) bool {
//     const T = @TypeOf(xs);

//     if (@typeInfo(T) != .@"struct")
//         return false;

//     const info = @typeInfo(T).@"struct";

//     inline for (info.fields) |elem| {
//         if (!trait.isZigString(elem.type))
//             return false;
//     }

//     return true;
// }

// inline fn tupleIntoSlices

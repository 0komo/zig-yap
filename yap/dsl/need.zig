const std = @import("std");

const Tuple = std.meta.Tuple;

pub const Need = union(enum) {
    exact: u8,
    in_range: Tuple(&.{ u8, u8 }),
    at_least: u8,

    pub fn exactly(n: u8) Need {
        return .{ .exact = n };
    }

    pub fn inRange(a: u8, b: u8) Need {
        return .{ .in_range = .{ a, b } };
    }

    pub fn atLeast(n: u8) Need {
        return .{ .at_least = n };
    }

    pub const anyNumber = Need.atLeast(0);

    pub const atLeastOne = Need.atLeast(1);

    pub const optional = Need.inRange(0, 1);
};

const std = @import("std");
const input = @embedFile("input/day02.txt");

pub fn main(init: std.process.Init) !void {
    const parsed_input = std.mem.trim(u8, input, "\n");
    const distance = try calculateDistance(parsed_input);
    std.debug.print("Total distance is: {d}\n", .{distance});

    const furthest_distance = try calculateFurthestDistance(init.gpa, parsed_input);
    std.debug.print("Furthest distance is: {d}\n", .{furthest_distance});
}

const robot_waypoint: []const u8 = "roygbv";
const furthest_order: []const u8 = "rvbgyo";

fn calculateDistance(program: []const u8) !usize {
    var current_position: usize = 0;
    var total_distance: usize = 0;

    for (program) |letter| {
        const target = std.mem.findScalar(u8, robot_waypoint, letter) orelse return error.UnknownLetter;

        if (current_position == target) {
            total_distance += 6;
        }

        var distance: usize = 0;
        if (target < current_position) {
            distance = robot_waypoint.len - current_position + target;
        } else {
            distance = target - current_position;
        }

        total_distance += distance;

        current_position = target;
    }

    return total_distance;
}

fn calculateFurthestDistance(allocator: std.mem.Allocator, program: []const u8) !usize {
    var counts: [robot_waypoint.len]u32 = @splat(0);

    for (program) |letter| {
        const index = std.mem.findScalar(u8, robot_waypoint, letter) orelse return error.UnknownLetter;
        counts[index] += 1;
    }

    const new_program = try allocator.alloc(u8, program.len);
    defer allocator.free(new_program);

    var used: usize = 0;
    for (furthest_order) |letter| {
        const index = std.mem.findScalar(u8, robot_waypoint, letter) orelse return error.UnknownLetter;
        for (0..counts[index]) |_| {
            new_program[used] = letter;
            used += 1;
        }
    }

    return calculateDistance(new_program);
}

test "for a program 'roygbv' we should have a calculated distance of 11" {
    try std.testing.expectEqual(11, calculateDistance("roygbv"));
}

test "for a program 'vbgyor' we should have a calculated distance of 30" {
    try std.testing.expectEqual(30, calculateDistance("vbgyor"));
}

test "for a program 'vvvvvv' we should have a calculated distance of 35" {
    try std.testing.expectEqual(35, calculateDistance("vvvvvv"));
}

test "when a program has an unknown letter, we return an UnknownLetter error" {
    try std.testing.expectError(error.UnknownLetter, calculateDistance("aoygbv"));
}

test "for a program 'rybryb' we should have a furthest distance of 32" {
    try std.testing.expectEqual(32, try calculateFurthestDistance(std.testing.allocator, "rybryb"));
}

test "for a program 'vrvbvg' we should have a furthest distance of 33" {
    try std.testing.expectEqual(33, try calculateFurthestDistance(std.testing.allocator, "vrvbvg"));
}

test "for a program 'groovyyoyo' we should have a furthest distance of 55" {
    try std.testing.expectEqual(55, try calculateFurthestDistance(std.testing.allocator, "groovyyoyo"));
}

test "for a program 'roygbvroygbvroygbv' we should have a furthest distance of 103" {
    try std.testing.expectEqual(103, try calculateFurthestDistance(std.testing.allocator, "roygbvroygbvroygbv"));
}

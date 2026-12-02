const std = @import("std");
const input = @embedFile("input/day02.txt");

pub fn main() !void {
    const parsed_input = std.mem.trim(u8, input, "\n");
    const distance = try calculateDistance(parsed_input);
    std.debug.print("Total distance is: {d}", .{ distance });
}

const robot_waypoint: []const u8 = "roygbv";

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

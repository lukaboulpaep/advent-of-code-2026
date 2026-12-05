const std = @import("std");
const input = @embedFile("input/day03.txt");

pub fn main() !void {
    const amount_of_squares = try calculateSquares(input);
    std.debug.print("Amount of squares from input: {d}", .{amount_of_squares});
}

fn calculateSquares(map: []const u8) !usize {
    const columns = std.mem.findScalar(u8, map, '\n') orelse return error.InvalidMap;
    // We do columns + 1 here, the reason for it can be explained with the following example:
    // Let's say we have a 5x5 grid, therefore columns will be 5 because \n is at index 5 as we have:
    // 0 1 2 3 4 5
    // # . . . # \n
    // but this is 6 bytes, since every row also contains its \n.
    // map.len gives us the amount of bytes the array holds, dividing by 5 bytes therefore wrongly represents the amount of bytes a row contains.
    // We round up because the last row might not end with a \n (like in the test map).
    // That row is then 1 byte short, and a normal division would drop it.
    const rows = try std.math.divCeil(usize, map.len, columns + 1);

    var count: usize = 0;
    for (map, 0..) |area, i| {
        switch (area) {
            '#' => {
                // Handle this tree as a top-left corner of a square.
                // Find possible other corners that can make a square with this tree.
                // Count all the squares and move on, next tree will be handled as a top-left corner again.
                var size: usize = 1;

                while (true) {
                    const found = findSquareCorners(map, columns, rows, i, size) catch |err| switch (err) {
                        error.OutOfBounds => break,
                    };

                    if (found) {
                        count += 1;
                    }

                    size += 1;
                }
            },
            '.' => continue,
            '\n' => continue,
            else => return error.InvalidAreaOnMap,
        }
    }

    return count;
}

fn findSquareCorners(
    map: []const u8,
    columns: usize,
    rows: usize,
    index: usize,
    size: usize,
) error{ OutOfBounds }!bool {
    // Every row is followed by its \n, so a row takes columns + 1 bytes.
    const bytes_per_row = columns + 1;
    const row = index / bytes_per_row;
    const column = index % bytes_per_row;

    if (row + size >= rows or column + size >= columns) {
        return error.OutOfBounds;
    }

    const top_right = index + size;
    const bottom_left = index + size * bytes_per_row;
    const bottom_right = bottom_left + size;

    return map[top_right] == '#' and map[bottom_left] == '#' and map[bottom_right] == '#';
}

test "5x5 map with one square" {
    const map =
        \\#...#
        \\.....
        \\.....
        \\.....
        \\#...#
    ;

    try std.testing.expectEqual(1, calculateSquares(map));
}

test "map with one square away from the edges" {
    const map =
        \\.#..#
        \\.....
        \\.....
        \\.#..#
        \\.....
    ;

    try std.testing.expectEqual(1, calculateSquares(map));
}

test "map with one 2x2 block" {
    const map =
        \\.....
        \\.....
        \\.##..
        \\.##..
        \\.....
    ;

    try std.testing.expectEqual(1, calculateSquares(map));
}

test "crowded map with one square" {
    const map =
        \\#.###
        \\.##.#
        \\##.##
        \\.#.#.
        \\.##.#
    ;

    try std.testing.expectEqual(1, calculateSquares(map));
}

test "4x4 map with a square inside a square" {
    const map =
        \\#..#
        \\.##.
        \\.##.
        \\#..#
    ;

    try std.testing.expectEqual(2, calculateSquares(map));
}

test "map with two squares sharing a corner" {
    const map =
        \\#...#
        \\.....
        \\..#.#
        \\.....
        \\#.#.#
    ;

    try std.testing.expectEqual(2, calculateSquares(map));
}

test "7x7 map with two overlapping squares" {
    const map =
        \\#...#..
        \\.......
        \\..#...#
        \\.......
        \\#...#..
        \\.......
        \\..#...#
    ;

    try std.testing.expectEqual(2, calculateSquares(map));
}

test "map with two separate 2x2 blocks" {
    const map =
        \\.##..
        \\.##.#
        \\.....
        \\#.##.
        \\..##.
    ;

    try std.testing.expectEqual(2, calculateSquares(map));
}

test "map with four small squares and one large" {
    const map =
        \\#.#.#
        \\.....
        \\#.#.#
        \\.....
        \\#.#.#
    ;

    try std.testing.expectEqual(5, calculateSquares(map));
}

test "full 5x5 map with 30 squares" {
    const map =
        \\#####
        \\#####
        \\#####
        \\#####
        \\#####
    ;

    try std.testing.expectEqual(30, calculateSquares(map));
}

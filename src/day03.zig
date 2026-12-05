const std = @import("std");
const input = @embedFile("input/day03.txt");

pub fn main() !void {
    const amount_of_squares = try calculateSquares(input, false);
    std.debug.print("Amount of squares from input: {d}\n", .{amount_of_squares});

    const amount_of_squares_with_rotated = try calculateSquares(input, true);
    std.debug.print("Amount of squares from input, rotated ones included: {d}\n", .{amount_of_squares_with_rotated});
}

fn calculateSquares(map: []const u8, include_rotated: bool) !usize {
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

                    if (include_rotated) {
                        count += countRotatedSquares(map, columns, rows, i, size);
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

fn countRotatedSquares(map: []const u8, columns: usize, rows: usize, index: usize, size: usize) usize {
    const bytes_per_row = columns + 1;
    const row: isize = @intCast(index / bytes_per_row);
    const column: isize = @intCast(index % bytes_per_row);

    // Like in calculateSquares, the tree at index is handled as the top corner of a square, A in isRotatedSquare.
    // A rotated square isn't standing straight, so it has no top-left corner, but it always has one top corner.
    // The first step from it goes `size` columns right and `row_step` rows down, and only steps that go right
    // and not up start from the top corner. So, like with top-left corners, every square is counted exactly once.
    // We try every row_step, because one size can have a rotated square for several of them.
    // row_step 0 is the straight square that findSquareCorners already checked, so we start at 1.
    var count: usize = 0;
    for (1..rows) |row_step| {
        if (isRotatedSquare(map, columns, rows, row, column, @intCast(row_step), @intCast(size))) {
            count += 1;
        }
    }

    return count;
}

fn isRotatedSquare(
    map: []const u8,
    columns: usize,
    rows: usize,
    row: isize,
    column: isize,
    row_step: isize,
    column_step: isize,
) bool {
    // A side is the step from one corner to the next, for example from A to B is 1 row down and 3 columns right:
    // .A...    A = (0,1)
    // ....B    B = (1,4)
    // .....    C = (4,3)
    // D....    D = (3,0)
    // ...C.
    // Walking around a square you make a quarter turn at every corner, so the next step is the same step turned.
    // Turning a step swaps what the numbers do:
    // - "3 columns right" becomes "3 rows down", so we add column_step to the row.
    // - "1 row down" becomes "1 column left", so we subtract row_step from the column.
    // From B (1,4), going 3 rows down and 1 column left lands on C (4,3).
    // From C (4,3), turning again gives 1 row up and 3 columns left, which lands on D (3,0).
    // From D (3,0), turning once more gives 3 rows up and 1 column right, which brings us back to A (0,1).
    // So we only need A and the first step to know where every corner should be.

    // B is A plus the step.
    const second_row = row + row_step;
    const second_column = column + column_step;

    // D is A plus the turned step.
    const fourth_row = row + column_step;
    const fourth_column = column - row_step;

    // C is B plus the turned step.
    const third_row = second_row + column_step;
    const third_column = second_column - row_step;

    return isTree(map, columns, rows, second_row, second_column) and
        isTree(map, columns, rows, third_row, third_column) and
        isTree(map, columns, rows, fourth_row, fourth_column);
}

fn isTree(map: []const u8, columns: usize, rows: usize, row: isize, column: isize) bool {
    if (row < 0 or column < 0) {
        return false;
    }

    if (row >= @as(isize, @intCast(rows)) or column >= @as(isize, @intCast(columns))) {
        return false;
    }

    const row_index: usize = @intCast(row);
    const column_index: usize = @intCast(column);
    const index = row_index * (columns + 1) + column_index;

    return map[index] == '#';
}

test "5x5 map with one square" {
    const map =
        \\#...#
        \\.....
        \\.....
        \\.....
        \\#...#
    ;

    try std.testing.expectEqual(1, calculateSquares(map, false));
}

test "map with one square away from the edges" {
    const map =
        \\.#..#
        \\.....
        \\.....
        \\.#..#
        \\.....
    ;

    try std.testing.expectEqual(1, calculateSquares(map, false));
}

test "map with one 2x2 block" {
    const map =
        \\.....
        \\.....
        \\.##..
        \\.##..
        \\.....
    ;

    try std.testing.expectEqual(1, calculateSquares(map, false));
}

test "crowded map with one square" {
    const map =
        \\#.###
        \\.##.#
        \\##.##
        \\.#.#.
        \\.##.#
    ;

    try std.testing.expectEqual(1, calculateSquares(map, false));
}

test "4x4 map with a square inside a square" {
    const map =
        \\#..#
        \\.##.
        \\.##.
        \\#..#
    ;

    try std.testing.expectEqual(2, calculateSquares(map, false));
}

test "map with two squares sharing a corner" {
    const map =
        \\#...#
        \\.....
        \\..#.#
        \\.....
        \\#.#.#
    ;

    try std.testing.expectEqual(2, calculateSquares(map, false));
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

    try std.testing.expectEqual(2, calculateSquares(map, false));
}

test "map with two separate 2x2 blocks" {
    const map =
        \\.##..
        \\.##.#
        \\.....
        \\#.##.
        \\..##.
    ;

    try std.testing.expectEqual(2, calculateSquares(map, false));
}

test "map with four small squares and one large" {
    const map =
        \\#.#.#
        \\.....
        \\#.#.#
        \\.....
        \\#.#.#
    ;

    try std.testing.expectEqual(5, calculateSquares(map, false));
}

test "full 5x5 map with 30 squares" {
    const map =
        \\#####
        \\#####
        \\#####
        \\#####
        \\#####
    ;

    try std.testing.expectEqual(30, calculateSquares(map, false));
}

test "rotated: map with one straight square" {
    const map =
        \\#...#
        \\.....
        \\.....
        \\.....
        \\#...#
    ;

    try std.testing.expectEqual(1, calculateSquares(map, true));
}

test "rotated: map with one tilted square" {
    const map =
        \\.#...
        \\....#
        \\.....
        \\#....
        \\...#.
    ;

    try std.testing.expectEqual(1, calculateSquares(map, true));
}

test "rotated: map with one diamond" {
    const map =
        \\..#..
        \\.....
        \\#...#
        \\.....
        \\..#..
    ;

    try std.testing.expectEqual(1, calculateSquares(map, true));
}

test "rotated: 7x7 map with one tilted square" {
    const map =
        \\....#..
        \\.......
        \\#......
        \\.......
        \\......#
        \\.......
        \\..#....
    ;

    try std.testing.expectEqual(1, calculateSquares(map, true));
}

test "rotated: straight grid with four small, a medium and a large square" {
    const map =
        \\#..#..#
        \\.......
        \\.......
        \\#..#..#
        \\.......
        \\.......
        \\#..#..#
    ;

    try std.testing.expectEqual(6, calculateSquares(map, true));
}

test "rotated: tilted grid with four small, a medium and a large square" {
    const map =
        \\..#....
        \\....#..
        \\.#....#
        \\...#...
        \\#....#.
        \\..#....
        \\....#..
    ;

    try std.testing.expectEqual(6, calculateSquares(map, true));
}

test "rotated: crowded map with 5 squares" {
    const map =
        \\#.###
        \\.##.#
        \\##.##
        \\.#.#.
        \\.##.#
    ;

    try std.testing.expectEqual(5, calculateSquares(map, true));
}

test "rotated: full 7x7 map with 196 squares" {
    const map =
        \\#######
        \\#######
        \\#######
        \\#######
        \\#######
        \\#######
        \\#######
    ;

    try std.testing.expectEqual(196, calculateSquares(map, true));
}

const std = @import("std");
const input = @embedFile("input/day01.txt");

const Number = u16;

pub fn main(init: std.process.Init) !void {
    const result = try findThreeMostCommonNumbers(init.gpa, input);
    std.debug.print("The three most common numbers: {d}, {d}, {d}\n", .{ result[0], result[1], result[2] });
    std.debug.print("Their product: {d}\n", .{product(result)});
}

fn product(numbers: [3]Number) u64 {
    return @as(u64, numbers[0]) * numbers[1] * numbers[2];
}

fn findThreeMostCommonNumbers(allocator: std.mem.Allocator, text: []const u8) ![3]Number {
    var counts = std.AutoHashMap(Number, u32).init(allocator);
    defer counts.deinit();

    var number_iterator = std.mem.tokenizeScalar(u8, text, '\n');
    while (number_iterator.next()) |line| {
        const number = std.fmt.parseInt(Number, line, 10) catch |err| switch (err) {
            error.Overflow => {
                std.debug.print("Number {s} doesn't fit in {d}\n", .{ line, std.math.maxInt(Number) });
                return err;
            },
            else => return err,
        };

        const entry = try counts.getOrPut(number);

        if (entry.found_existing) {
            entry.value_ptr.* += 1;
        } else {
            entry.value_ptr.* = 1;
        }
    }

    switch (counts.count()) {
        0...2 => return error.NotEnoughNumbers,
        3 => {
            var three: [3]NumberCount = undefined;
            var count_iterator = counts.iterator();
            var i: usize = 0;
            while (count_iterator.next()) |entry| : (i += 1) {
                three[i] = .{ .number = entry.key_ptr.*, .count = entry.value_ptr.* };
            }

            std.mem.sort(NumberCount, &three, {}, isMoreCommon);
            return .{ three[0].number, three[1].number, three[2].number };
        },
        else => {},
    }

    var number_counts: std.ArrayList(NumberCount) = .empty;
    defer number_counts.deinit(allocator);

    var count_iterator = counts.iterator();
    while (count_iterator.next()) |entry| {
        try number_counts.append(allocator, .{ .number = entry.key_ptr.*, .count = entry.value_ptr.* });
    }

    std.mem.sort(NumberCount, number_counts.items, {}, isMoreCommon);

    const sorted = number_counts.items;
    return .{ sorted[0].number, sorted[1].number, sorted[2].number };
}

const NumberCount = struct {
    number: Number,
    count: u32,
};

fn isMoreCommon(_: void, a: NumberCount, b: NumberCount) bool {
    if (a.count != b.count) return a.count > b.count;
    return a.number < b.number;
}

test "excercise example" {
    const example =
        \\57
        \\57
        \\55
        \\57
        \\76
        \\78
        \\57
        \\45
        \\43
        \\78
        \\43
        \\76
        \\43
        \\78
        \\57
        \\45
        \\57
        \\76
        \\43
        \\43
        \\76
    ;
    // 57 appears 6 times, 43 appears 5 times, 76 appears 4 times.
    try std.testing.expectEqual([3]Number{ 57, 43, 76 }, try findThreeMostCommonNumbers(std.testing.allocator, example));
}

test "ties are ordered smallest first" {
    try std.testing.expectEqual([3]Number{ 3, 5, 9 }, try findThreeMostCommonNumbers(std.testing.allocator, "9\n5\n3\n"));
}

test "number too big for Number returns Overflow" {
    // Builds "1\n2\n<maxInt + 1>", so the test still works if Number changes.
    var buf: [64]u8 = undefined;
    const text = try std.fmt.bufPrint(&buf, "1\n2\n{d}\n", .{@as(u64, std.math.maxInt(Number)) + 1});
    try std.testing.expectError(error.Overflow, findThreeMostCommonNumbers(std.testing.allocator, text));
}

test "fewer than three different numbers" {
    try std.testing.expectError(error.NotEnoughNumbers, findThreeMostCommonNumbers(std.testing.allocator, "1\n1\n2\n"));
}

test "product of the example's top three" {
    // 57 * 43 * 76
    try std.testing.expectEqual(186276, product(.{ 57, 43, 76 }));
}

test "product doesn't overflow at the largest Number" {
    const max: u64 = std.math.maxInt(Number);
    try std.testing.expectEqual(max * max * max, product(.{ std.math.maxInt(Number), std.math.maxInt(Number), std.math.maxInt(Number) }));
}

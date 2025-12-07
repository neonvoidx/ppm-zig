const std = @import("std");

const ppm = @import("ppm");

const P3 = "P3";
const WIDTH = 256;
const HEIGHT = 256;
const MAXVAL = 255;

pub fn main() !void {
    // Create file
    const file = try std.fs.cwd().createFile("test.ppm", .{});
    defer file.close();
    // Create header information formatting
    const header = std.fmt.allocPrint(std.heap.page_allocator, "{s}\n{d} {d}\n{d}\n", .{ P3, WIDTH, HEIGHT, MAXVAL }) catch {
        std.debug.print("Error formatting header information", .{});
        return;
    };
    defer std.heap.page_allocator.free(header);
    // write header
    try file.writeAll(header);

    // Random generation
    var prng = std.Random.DefaultPrng.init(blk: {
        var seed: u64 = undefined;
        try std.posix.getrandom(std.mem.asBytes(&seed));
        break :blk seed;
    });
    const rand = prng.random();

    // For loop through WIDTH x HEIGHT
    // write random rgb values
    for (0..WIDTH) |_| {
        for (0..HEIGHT) |_| {
            const r = rand.intRangeAtMost(u8, 0, MAXVAL);
            const g = rand.intRangeAtMost(u8, 0, MAXVAL);
            const b = rand.intRangeAtMost(u8, 0, MAXVAL);

            const color = std.fmt.allocPrint(std.heap.page_allocator, "{d} {d} {d} ", .{ r, g, b }) catch {
                std.debug.print("Error creating color from RGB", .{});
                return;
            };

            try file.writeAll(color);
        }
        try file.writeAll("\n");
    }
}

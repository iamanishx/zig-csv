const std = @import("std");

pub fn main() !void {
    var gpa = std.heap.GeneralPurposeAllocator(.{}){};
    defer _ = gpa.deinit();
    const allocator = gpa.allocator();

    const file_path = "main.csv";
    const file_content = std.fs.cwd().readFileAlloc(allocator, file_path, 1024 * 1024) catch |err| {
        std.debug.print("Error reading file '{s}': {}\n", .{ file_path, err });
        return;
    };
    defer allocator.free(file_content);

    std.debug.print("Successfully read '{s}' ({d} bytes)\n\n", .{ file_path, file_content.len });

    var lines = std.mem.splitScalar(u8, file_content, '\n');

    var row_index: usize = 0;
    while (lines.next()) |line| : (row_index += 1) {
        const trimmed_line = std.mem.trimRight(u8, line, "\r");

        if (trimmed_line.len == 0) continue;

        std.debug.print("Row {d}: ", .{row_index});

        var columns = std.mem.splitScalar(u8, trimmed_line, ',');
        while (columns.next()) |column| {
            std.debug.print("[{s}] ", .{column});
        }
        std.debug.print("\n", .{});
    }
}

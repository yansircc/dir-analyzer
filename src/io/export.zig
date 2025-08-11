const std = @import("std");
const types = @import("../models/types.zig");
const utils = @import("../utils/utils.zig");

const AppInfo = types.AppInfo;

pub fn exportToCsv(apps: []AppInfo, file_path: []const u8) !void {
    const file = try std.fs.cwd().createFile(file_path, .{});
    defer file.close();
    
    const writer = file.writer();
    try writer.print("应用名称,路径,大小(字节),大小(格式化),Bundle ID,版本,系统应用\n", .{});
    
    for (apps) |app| {
        const formatted = utils.formatSize(app.size);
        const bundle_id = app.bundle_id orelse "";
        const version = app.version orelse "";
        
        try writer.print("\"{s}\",\"{s}\",{d},\"{d:.2} {s}\",\"{s}\",\"{s}\",{s}\n", .{
            app.name,
            app.path,
            app.size,
            formatted.value,
            utils.unitToString(formatted.unit),
            bundle_id,
            version,
            if (app.is_system) "是" else "否",
        });
    }
}

pub fn exportToJson(_: std.mem.Allocator, apps: []AppInfo, file_path: []const u8) !void {
    const file = try std.fs.cwd().createFile(file_path, .{});
    defer file.close();
    
    const writer = file.writer();
    try writer.writeAll("{\n  \"applications\": [\n");
    
    for (apps, 0..) |app, i| {
        const formatted = utils.formatSize(app.size);
        const bundle_id = app.bundle_id orelse "";
        const version = app.version orelse "";
        
        try writer.writeAll("    {\n");
        try writer.print("      \"name\": \"{s}\",\n", .{app.name});
        try writer.print("      \"path\": \"{s}\",\n", .{app.path});
        try writer.print("      \"size_bytes\": {d},\n", .{app.size});
        try writer.print("      \"size_formatted\": \"{d:.2} {s}\",\n", .{ formatted.value, utils.unitToString(formatted.unit) });
        try writer.print("      \"bundle_id\": \"{s}\",\n", .{bundle_id});
        try writer.print("      \"version\": \"{s}\",\n", .{version});
        try writer.print("      \"is_system\": {s}\n", .{if (app.is_system) "true" else "false"});
        
        if (i == apps.len - 1) {
            try writer.writeAll("    }\n");
        } else {
            try writer.writeAll("    },\n");
        }
    }
    
    try writer.writeAll("  ],\n");
    try writer.writeAll("  \"summary\": {\n");
    
    var total_size: u64 = 0;
    for (apps) |app| {
        total_size += app.size;
    }
    
    const total_formatted = utils.formatSize(total_size);
    const avg_size = if (apps.len > 0) total_size / apps.len else 0;
    const avg_formatted = utils.formatSize(avg_size);
    
    try writer.print("    \"total_apps\": {d},\n", .{apps.len});
    try writer.print("    \"total_size_bytes\": {d},\n", .{total_size});
    try writer.print("    \"total_size_formatted\": \"{d:.2} {s}\",\n", .{ total_formatted.value, utils.unitToString(total_formatted.unit) });
    try writer.print("    \"average_size_bytes\": {d},\n", .{avg_size});
    try writer.print("    \"average_size_formatted\": \"{d:.2} {s}\"\n", .{ avg_formatted.value, utils.unitToString(avg_formatted.unit) });
    try writer.writeAll("  }\n");
    try writer.writeAll("}\n");
}
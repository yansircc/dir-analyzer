const std = @import("std");
const print = std.debug.print;
const types = @import("../models/types.zig");
const utils = @import("../utils/utils.zig");

const AppInfo = types.AppInfo;
const Config = types.Config;

pub fn printProgressBar(completed: u32, total: u32, width: u32) void {
    const progress = if (total > 0) @as(f64, @floatFromInt(completed)) / @as(f64, @floatFromInt(total)) else 0.0;
    const filled = @as(u32, @intFromFloat(progress * @as(f64, @floatFromInt(width))));
    
    print("\r[", .{});
    for (0..width) |i| {
        if (i < filled) {
            print("█", .{});
        } else {
            print("░", .{});
        }
    }
    print("] {d}/{d} ({d:.1}%)", .{ completed, total, progress * 100.0 });
}

pub fn filterApps(apps: []AppInfo, config: Config) []AppInfo {
    var filtered_count: usize = 0;
    const min_size_bytes = @as(u64, @intFromFloat(config.min_size_mb * 1024 * 1024));
    
    for (apps) |app| {
        if (app.size >= min_size_bytes and (config.show_system or !app.is_system)) {
            apps[filtered_count] = app;
            filtered_count += 1;
        }
    }
    
    return apps[0..filtered_count];
}

pub fn printAppsReport(apps: []AppInfo, config: Config) void {
    if (apps.len == 0) {
        print("未找到任何应用程序\n", .{});
        return;
    }
    
    var total_size: u64 = 0;
    for (apps) |app| {
        total_size += app.size;
    }
    
    const total_formatted = utils.formatSize(total_size);
    const avg_size = total_size / apps.len;
    const avg_formatted = utils.formatSize(avg_size);
    
    print("\n", .{});
    print("📱 Applications 空间分析报告\n", .{});
    print("════════════════════════════════════════════════════════════════\n", .{});
    print("📊 概览统计\n", .{});
    print("   总应用数量: {d} 个\n", .{apps.len});
    print("   总占用空间: {d:.2} {s}\n", .{ total_formatted.value, utils.unitToString(total_formatted.unit) });
    print("   平均大小: {d:.2} {s}\n", .{ avg_formatted.value, utils.unitToString(avg_formatted.unit) });
    
    if (apps.len > 0) {
        const largest_formatted = utils.formatSize(apps[0].size);
        print("   最大应用: {s} ({d:.2} {s})\n", .{ apps[0].name, largest_formatted.value, utils.unitToString(largest_formatted.unit) });
    }
    
    const display_count = @min(apps.len, config.top_count);
    print("\n🏆 占用空间 TOP {d}\n", .{display_count});
    print("   序号  应用名称                    大小          占比\n", .{});
    print("   ────────────────────────────────────────────────────\n", .{});
    
    for (apps[0..display_count], 1..) |app, i| {
        const formatted = utils.formatSize(app.size);
        const percentage = if (total_size > 0) @as(f64, @floatFromInt(app.size)) / @as(f64, @floatFromInt(total_size)) * 100.0 else 0.0;
        
        const bar_length = @as(u32, @intFromFloat(percentage / 5.0));
        
        print("   {d:2}   {s:<25} {d:6.2} {s:2}  {d:5.1}% ", .{ i, app.name[0..@min(app.name.len, 25)], formatted.value, utils.unitToString(formatted.unit), percentage });
        
        for (0..bar_length) |_| {
            print("█", .{});
        }
        print("\n", .{});
    }
    print("\n", .{});
}
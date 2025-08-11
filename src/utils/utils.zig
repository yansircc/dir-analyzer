const std = @import("std");
const types = @import("../models/types.zig");
const SizeUnit = types.SizeUnit;
const FormattedSize = types.FormattedSize;
const AppInfo = types.AppInfo;
const SortOrder = types.SortOrder;

pub fn formatSize(bytes: u64) FormattedSize {
    const size_f = @as(f64, @floatFromInt(bytes));
    
    if (bytes < 1024) {
        return FormattedSize{ .value = size_f, .unit = .bytes };
    } else if (bytes < 1024 * 1024) {
        return FormattedSize{ .value = size_f / 1024.0, .unit = .kb };
    } else if (bytes < 1024 * 1024 * 1024) {
        return FormattedSize{ .value = size_f / (1024.0 * 1024.0), .unit = .mb };
    } else if (bytes < 1024 * 1024 * 1024 * 1024) {
        return FormattedSize{ .value = size_f / (1024.0 * 1024.0 * 1024.0), .unit = .gb };
    } else {
        return FormattedSize{ .value = size_f / (1024.0 * 1024.0 * 1024.0 * 1024.0), .unit = .tb };
    }
}

pub inline fn unitToString(unit: SizeUnit) []const u8 {
    return switch (unit) {
        .bytes => "B",
        .kb => "KB",
        .mb => "MB",
        .gb => "GB",
        .tb => "TB",
    };
}

pub fn calculateDirSize(allocator: std.mem.Allocator, path: []const u8) !u64 {
    var total_size: u64 = 0;
    
    var dir = std.fs.cwd().openDir(path, .{ .iterate = true }) catch |err| switch (err) {
        error.FileNotFound, error.AccessDenied, error.NotDir => return 0,
        else => return 0,
    };
    defer dir.close();
    
    var walker = dir.walk(allocator) catch return 0;
    defer walker.deinit();
    
    while (walker.next() catch return total_size) |entry| {
        if (entry.kind == .file) {
            const file = dir.openFile(entry.path, .{}) catch continue;
            defer file.close();
            
            const stat = file.stat() catch continue;
            total_size += stat.size;
        }
    }
    
    return total_size;
}

pub fn isAppBundle(name: []const u8) bool {
    return std.mem.endsWith(u8, name, ".app");
}

pub fn extractAppName(full_name: []const u8) []const u8 {
    if (std.mem.endsWith(u8, full_name, ".app")) {
        return full_name[0..full_name.len - 4];
    }
    return full_name;
}

pub fn sortApps(apps: []AppInfo, order: SortOrder) void {
    const Context = struct {
        sort_order: SortOrder,
        
        fn lessThan(context: @This(), a: AppInfo, b: AppInfo) bool {
            return switch (context.sort_order) {
                .size_desc => a.size > b.size,
                .size_asc => a.size < b.size,
                .name_asc => std.mem.lessThan(u8, a.name, b.name),
                .name_desc => std.mem.lessThan(u8, b.name, a.name),
            };
        }
    };
    
    std.mem.sort(AppInfo, apps, Context{ .sort_order = order }, Context.lessThan);
}
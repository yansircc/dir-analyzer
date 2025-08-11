const std = @import("std");
const ArrayList = std.ArrayList;
const print = std.debug.print;
const types = @import("../models/types.zig");
const utils = @import("../utils/utils.zig");
const plist = @import("../io/plist.zig");

const AppInfo = types.AppInfo;
const ProgressInfo = types.ProgressInfo;

pub fn scanApplications(allocator: std.mem.Allocator, progress: *ProgressInfo) !ArrayList(AppInfo) {
    var apps = ArrayList(AppInfo).init(allocator);
    
    const applications_path = "/Applications";
    var dir = std.fs.cwd().openDir(applications_path, .{ .iterate = true }) catch |err| switch (err) {
        error.FileNotFound => {
            print("错误：无法访问 /Applications 目录\n", .{});
            return apps;
        },
        error.AccessDenied => {
            print("错误：无权限访问 /Applications 目录\n", .{});
            return apps;
        },
        else => {
            print("错误：无法打开 /Applications 目录: {}\n", .{err});
            return apps;
        },
    };
    defer dir.close();
    
    var app_list = ArrayList([]const u8).init(allocator);
    defer {
        for (app_list.items) |item| {
            allocator.free(item);
        }
        app_list.deinit();
    }
    
    var iterator = dir.iterate();
    while (iterator.next() catch null) |entry| {
        if (entry.kind == .directory and utils.isAppBundle(entry.name)) {
            const app_name = try allocator.dupe(u8, entry.name);
            try app_list.append(app_name);
        }
    }
    
    progress.total_apps = @intCast(app_list.items.len);
    
    for (app_list.items) |app_name| {
        progress.setCurrentApp(utils.extractAppName(app_name));
        
        const app_path = try std.fmt.allocPrint(allocator, "{s}/{s}", .{ applications_path, app_name });
        
        const size = utils.calculateDirSize(allocator, app_path) catch 0;
        
        const plist_info = plist.parseInfoPlist(allocator, app_path);
        
        const display_name = try allocator.dupe(u8, utils.extractAppName(app_name));
        
        const is_system = std.mem.startsWith(u8, app_path, "/Applications") and 
                         (std.mem.indexOf(u8, app_path, "Xcode") != null or
                          std.mem.indexOf(u8, app_path, "Safari") != null or
                          std.mem.indexOf(u8, app_path, "Mail") != null or
                          std.mem.indexOf(u8, app_path, "Photos") != null);
        
        try apps.append(AppInfo{
            .name = display_name,
            .path = app_path,
            .size = size,
            .bundle_id = plist_info.bundle_id,
            .version = plist_info.version,
            .is_system = is_system,
        });
        
        progress.incrementCompleted();
    }
    
    return apps;
}
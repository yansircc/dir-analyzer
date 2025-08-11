const std = @import("std");

pub fn parseInfoPlist(allocator: std.mem.Allocator, app_path: []const u8) struct { bundle_id: ?[]const u8, version: ?[]const u8 } {
    const info_plist_path = std.fmt.allocPrint(allocator, "{s}/Contents/Info.plist", .{app_path}) catch return .{ .bundle_id = null, .version = null };
    defer allocator.free(info_plist_path);
    
    const file = std.fs.cwd().openFile(info_plist_path, .{}) catch return .{ .bundle_id = null, .version = null };
    defer file.close();
    
    const content = file.readToEndAlloc(allocator, 1024 * 1024) catch return .{ .bundle_id = null, .version = null };
    defer allocator.free(content);
    
    var bundle_id: ?[]const u8 = null;
    var version: ?[]const u8 = null;
    
    if (std.mem.indexOf(u8, content, "<key>CFBundleIdentifier</key>")) |start| {
        if (std.mem.indexOf(u8, content[start..], "<string>")) |string_start| {
            const string_pos = start + string_start + 8;
            if (std.mem.indexOf(u8, content[string_pos..], "</string>")) |end| {
                const id_str = content[string_pos..string_pos + end];
                bundle_id = allocator.dupe(u8, id_str) catch null;
            }
        }
    }
    
    if (std.mem.indexOf(u8, content, "<key>CFBundleShortVersionString</key>")) |start| {
        if (std.mem.indexOf(u8, content[start..], "<string>")) |string_start| {
            const string_pos = start + string_start + 8;
            if (std.mem.indexOf(u8, content[string_pos..], "</string>")) |end| {
                const ver_str = content[string_pos..string_pos + end];
                version = allocator.dupe(u8, ver_str) catch null;
            }
        }
    }
    
    return .{ .bundle_id = bundle_id, .version = version };
}
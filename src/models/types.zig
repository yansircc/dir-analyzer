const std = @import("std");
const Thread = std.Thread;
const Mutex = Thread.Mutex;

pub const SizeUnit = enum {
    bytes,
    kb,
    mb,
    gb,
    tb,
};

pub const FormattedSize = struct {
    value: f64,
    unit: SizeUnit,
};

pub const SortOrder = enum {
    size_desc,
    size_asc,
    name_asc,
    name_desc,
    
    pub fn fromString(str: []const u8) ?SortOrder {
        if (std.mem.eql(u8, str, "size") or std.mem.eql(u8, str, "size-desc")) {
            return .size_desc;
        } else if (std.mem.eql(u8, str, "size-asc")) {
            return .size_asc;
        } else if (std.mem.eql(u8, str, "name") or std.mem.eql(u8, str, "name-asc")) {
            return .name_asc;
        } else if (std.mem.eql(u8, str, "name-desc")) {
            return .name_desc;
        }
        return null;
    }
};

pub const OutputFormat = enum {
    table,
    csv,
    json,
    
    pub fn fromString(str: []const u8) ?OutputFormat {
        if (std.mem.eql(u8, str, "table")) {
            return .table;
        } else if (std.mem.eql(u8, str, "csv")) {
            return .csv;
        } else if (std.mem.eql(u8, str, "json")) {
            return .json;
        }
        return null;
    }
};

pub const Config = struct {
    sort_order: SortOrder = .size_desc,
    output_format: OutputFormat = .table,
    top_count: u32 = 15,
    min_size_mb: f64 = 0,
    show_system: bool = true,
    export_path: ?[]const u8 = null,
};

pub const AppInfo = struct {
    name: []const u8,
    path: []const u8,
    size: u64,
    bundle_id: ?[]const u8,
    version: ?[]const u8,
    is_system: bool,
    
    pub fn deinit(self: *AppInfo, allocator: std.mem.Allocator) void {
        allocator.free(self.name);
        allocator.free(self.path);
        if (self.bundle_id) |bid| allocator.free(bid);
        if (self.version) |ver| allocator.free(ver);
    }
};

pub const ProgressInfo = struct {
    mutex: Mutex = .{},
    total_apps: u32 = 0,
    completed_apps: u32 = 0,
    current_app: ?[]const u8 = null,
    
    pub fn setCurrentApp(self: *ProgressInfo, name: []const u8) void {
        self.mutex.lock();
        defer self.mutex.unlock();
        self.current_app = name;
    }
    
    pub fn incrementCompleted(self: *ProgressInfo) void {
        self.mutex.lock();
        defer self.mutex.unlock();
        self.completed_apps += 1;
    }
    
    pub fn getProgress(self: *ProgressInfo) struct { completed: u32, total: u32, current: ?[]const u8 } {
        self.mutex.lock();
        defer self.mutex.unlock();
        return .{ .completed = self.completed_apps, .total = self.total_apps, .current = self.current_app };
    }
};
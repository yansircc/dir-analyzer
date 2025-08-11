const std = @import("std");
const types = @import("../models/types.zig");

pub const ConfigManager = struct {
    allocator: std.mem.Allocator,
    config: types.Config,
    config_path: ?[]const u8,
    
    pub fn init(allocator: std.mem.Allocator) ConfigManager {
        return .{
            .allocator = allocator,
            .config = types.Config{
                .sort_order = .size_desc,
                .output_format = .table,
                .filter_system = false,
                .min_size = 0,
                .export_path = null,
            },
            .config_path = null,
        };
    }
    
    pub fn loadFromFile(self: *ConfigManager, path: []const u8) !void {
        const file = std.fs.cwd().openFile(path, .{}) catch |err| switch (err) {
            error.FileNotFound => return,
            else => return err,
        };
        defer file.close();
        
        const file_size = try file.getEndPos();
        const contents = try self.allocator.alloc(u8, file_size);
        defer self.allocator.free(contents);
        
        _ = try file.read(contents);
        
        var parser = std.json.Parser.init(self.allocator, false);
        defer parser.deinit();
        
        var tree = try parser.parse(contents);
        defer tree.deinit();
        
        const root = tree.root;
        
        if (root.Object.get("sort_order")) |value| {
            if (value == .String) {
                self.config.sort_order = types.SortOrder.fromString(value.String) orelse .size_desc;
            }
        }
        
        if (root.Object.get("output_format")) |value| {
            if (value == .String) {
                self.config.output_format = types.OutputFormat.fromString(value.String) orelse .table;
            }
        }
        
        if (root.Object.get("filter_system")) |value| {
            if (value == .Bool) {
                self.config.filter_system = value.Bool;
            }
        }
        
        if (root.Object.get("min_size")) |value| {
            if (value == .Integer) {
                self.config.min_size = @intCast(value.Integer);
            }
        }
        
        self.config_path = path;
    }
    
    pub fn saveToFile(self: *ConfigManager, path: []const u8) !void {
        const file = try std.fs.cwd().createFile(path, .{});
        defer file.close();
        
        var json_writer = std.json.writeStream(file.writer(), 4);
        
        try json_writer.beginObject();
        
        try json_writer.objectField("sort_order");
        try json_writer.write(@tagName(self.config.sort_order));
        
        try json_writer.objectField("output_format");
        try json_writer.write(@tagName(self.config.output_format));
        
        try json_writer.objectField("filter_system");
        try json_writer.write(self.config.filter_system);
        
        try json_writer.objectField("min_size");
        try json_writer.write(self.config.min_size);
        
        try json_writer.endObject();
    }
    
    pub fn merge(self: *ConfigManager, other: types.Config) void {
        if (other.export_path) |_| {
            self.config.export_path = other.export_path;
        }
        
        if (other.min_size > 0) {
            self.config.min_size = other.min_size;
        }
        
        self.config.sort_order = other.sort_order;
        self.config.output_format = other.output_format;
        self.config.filter_system = other.filter_system;
    }
    
    pub fn deinit(self: *ConfigManager) void {
        if (self.config.export_path) |path| {
            self.allocator.free(path);
        }
    }
};
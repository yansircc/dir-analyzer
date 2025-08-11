const std = @import("std");

pub const AppAnalyzerError = error{
    PermissionDenied,
    PathNotFound,
    InvalidPlistFormat,
    MemoryAllocationFailed,
    SystemError,
    InvalidArgument,
    ExportFailed,
    ScanFailed,
};

pub const DirSizeError = error{
    PathNotFound,
    PermissionDenied,
    NotDirectory,
    InvalidPath,
    ThreadSpawnFailed,
};

pub const ErrorContext = struct {
    message: []const u8,
    error_type: anyerror,
    path: ?[]const u8 = null,
    
    pub fn format(self: ErrorContext, allocator: std.mem.Allocator) ![]u8 {
        if (self.path) |p| {
            return std.fmt.allocPrint(allocator, "错误: {s} (路径: {s}, 类型: {})", .{
                self.message,
                p,
                self.error_type,
            });
        } else {
            return std.fmt.allocPrint(allocator, "错误: {s} (类型: {})", .{
                self.message,
                self.error_type,
            });
        }
    }
};

pub fn handleError(err: anyerror, context: []const u8) void {
    const print = std.debug.print;
    
    switch (err) {
        error.PathNotFound => print("错误: 路径不存在 - {s}\n", .{context}),
        error.PermissionDenied => print("错误: 权限不足 - {s}\n", .{context}),
        error.InvalidPlistFormat => print("错误: 无效的 plist 格式 - {s}\n", .{context}),
        error.MemoryAllocationFailed => print("错误: 内存分配失败 - {s}\n", .{context}),
        error.NotDirectory => print("错误: 不是目录 - {s}\n", .{context}),
        error.InvalidArgument => print("错误: 无效参数 - {s}\n", .{context}),
        error.ExportFailed => print("错误: 导出失败 - {s}\n", .{context}),
        error.ScanFailed => print("错误: 扫描失败 - {s}\n", .{context}),
        error.ThreadSpawnFailed => print("错误: 线程创建失败 - {s}\n", .{context}),
        else => print("错误: {} - {s}\n", .{ err, context }),
    }
}
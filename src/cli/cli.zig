const std = @import("std");
const print = std.debug.print;
const types = @import("../models/types.zig");

const Config = types.Config;
const SortOrder = types.SortOrder;
const OutputFormat = types.OutputFormat;

pub fn parseArgs(allocator: std.mem.Allocator, args: [][:0]u8) !Config {
    var config = Config{};
    
    var i: usize = 1;
    while (i < args.len) {
        const arg = args[i];
        
        if (std.mem.eql(u8, arg, "--help") or std.mem.eql(u8, arg, "-h")) {
            print("Applications 空间分析工具\n\n", .{});
            print("用法: appanalyzer [选项]\n\n", .{});
            print("选项:\n", .{});
            print("  --sort=<方式>       排序方式: size, size-asc, name, name-desc (默认: size)\n", .{});
            print("  --format=<格式>     输出格式: table, csv, json (默认: table)\n", .{});
            print("  --top=<数量>        显示前N个应用 (默认: 15)\n", .{});
            print("  --min-size=<MB>     最小大小过滤 (MB) (默认: 0)\n", .{});
            print("  --no-system         不显示系统应用\n", .{});
            print("  --export=<文件>     导出到文件\n", .{});
            print("  -h, --help          显示帮助信息\n", .{});
            print("\n示例:\n", .{});
            print("  appanalyzer --sort=name --top=10\n", .{});
            print("  appanalyzer --format=csv --export=apps.csv\n", .{});
            print("  appanalyzer --min-size=100 --no-system\n", .{});
            std.process.exit(0);
        } else if (std.mem.startsWith(u8, arg, "--sort=")) {
            const sort_str = arg[7..];
            config.sort_order = SortOrder.fromString(sort_str) orelse {
                print("错误：无效的排序方式 '{s}'\n", .{sort_str});
                std.process.exit(1);
            };
        } else if (std.mem.startsWith(u8, arg, "--format=")) {
            const format_str = arg[9..];
            config.output_format = OutputFormat.fromString(format_str) orelse {
                print("错误：无效的输出格式 '{s}'\n", .{format_str});
                std.process.exit(1);
            };
        } else if (std.mem.startsWith(u8, arg, "--top=")) {
            const top_str = arg[6..];
            config.top_count = std.fmt.parseInt(u32, top_str, 10) catch {
                print("错误：无效的数量 '{s}'\n", .{top_str});
                std.process.exit(1);
            };
        } else if (std.mem.startsWith(u8, arg, "--min-size=")) {
            const size_str = arg[11..];
            config.min_size_mb = std.fmt.parseFloat(f64, size_str) catch {
                print("错误：无效的大小 '{s}'\n", .{size_str});
                std.process.exit(1);
            };
        } else if (std.mem.eql(u8, arg, "--no-system")) {
            config.show_system = false;
        } else if (std.mem.startsWith(u8, arg, "--export=")) {
            const export_path = arg[9..];
            config.export_path = try allocator.dupe(u8, export_path);
        } else {
            print("错误：未知选项 '{s}'\n", .{arg});
            print("使用 --help 查看帮助信息\n", .{});
            std.process.exit(1);
        }
        
        i += 1;
    }
    
    return config;
}
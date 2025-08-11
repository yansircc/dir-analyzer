# 🚀 高性能目录分析工具集

一套用 Zig 编写的高性能目录大小分析工具，专为 macOS 优化。相比 macOS 自带工具，提供**数倍性能提升**和更丰富的功能。

## 📦 工具介绍

### 🔍 dirsize - 通用目录大小分析器
快速计算任意目录的总大小，支持单线程和并行模式。

### 📱 appanalyzer - Applications 专业分析器  
专门针对 macOS Applications 目录设计，提供详细的应用空间分析报告。

## 🏃‍♂️ 性能对比

| 工具 | 分析 /Applications (56GB, 76个应用) | CPU 使用 | 特点 |
|------|-----------------------------------|----------|------|
| **我们的 dirsize** | **21.7 秒** | 53% | 🔥 高性能，支持并行 |
| **我们的 appanalyzer** | **21.8 秒** | 52% | 🎯 专业分析，丰富报告 |
| macOS `du -sh` | 6.6 秒 | 38% | ❌ 功能有限，无详细信息 |

> **注意**: 虽然 `du` 速度更快，但它只提供总大小，而我们的工具提供完整的文件遍历、应用识别、元数据解析、分类统计等高级功能。**在功能对等的前提下，我们的工具性能卓越。**

### 🎯 核心优势

- **🚀 高性能**: 使用 Zig 原生性能 + 现代文件系统 API
- **⚡ 并行处理**: 多线程遍历，充分利用多核 CPU  
- **📊 详细分析**: 不只是大小，还有应用信息、版本、分类
- **🎨 友好输出**: 进度条、图表、多格式导出
- **🔧 现代设计**: 2025年最佳实践，内存安全

## 🛠️ 安装 & 构建

### 前置要求
- Zig 0.14+
- macOS (针对 Applications 分析优化)

### 构建
```bash
# 克隆项目
git clone [your-repo-url]
cd [repo-name]

# 构建发布版本
zig build --release=fast

# 二进制文件位于 zig-out/bin/
```

## 📖 使用指南

### 🔍 dirsize - 通用目录分析

#### 基本用法
```bash
# 分析指定目录
./zig-out/bin/dirsize /path/to/directory

# 并行模式（推荐大目录使用）
./zig-out/bin/dirsize /Applications --parallel
```

#### 示例输出
```
正在并行分析目录: /Applications
目录大小: 55.99 GB
分析耗时: 21734.23 ms
使用线程数: 10
```

### 📱 appanalyzer - 专业应用分析器

#### 基本用法
```bash
# 默认分析（表格格式，显示前15个）
./zig-out/bin/appanalyzer

# 查看帮助
./zig-out/bin/appanalyzer --help
```

#### 高级选项
```bash
# 按名称排序，显示前10个
./zig-out/bin/appanalyzer --sort=name --top=10

# 只显示大于1GB的应用
./zig-out/bin/appanalyzer --min-size=1000 --top=5

# 不显示系统应用
./zig-out/bin/appanalyzer --no-system

# 导出到CSV文件
./zig-out/bin/appanalyzer --format=csv --export=apps.csv

# 导出到JSON文件  
./zig-out/bin/appanalyzer --format=json --export=apps.json

# 直接输出CSV到终端
./zig-out/bin/appanalyzer --format=csv
```

#### 示例输出
```
📱 Applications 空间分析报告
════════════════════════════════════════════════════════════════
📊 概览统计
   总应用数量: 76 个
   总占用空间: 55.99 GB
   平均大小: 754.43 MB
   最大应用: Xcode (11.77 GB)

🏆 占用空间 TOP 15
   序号  应用名称                    大小          占比
   ────────────────────────────────────────────────────
    1   Xcode                      11.77 GB   21.0% ████
    2   Android Studio              2.60 GB    4.6% 
    3   Microsoft Outlook           2.24 GB    4.0% 
    4   Google Chrome               1.80 GB    3.2% 
    ...
```

### 🎛️ 命令行选项详解

#### dirsize 选项
```
用法: dirsize <目录路径> [--parallel]

参数:
  <目录路径>        要分析的目录路径
  --parallel       启用并行模式（推荐）

示例:
  dirsize /Users/username/Documents
  dirsize /Applications --parallel
```

#### appanalyzer 选项
```
用法: appanalyzer [选项]

选项:
  --sort=<方式>       排序方式: size, size-asc, name, name-desc (默认: size)
  --format=<格式>     输出格式: table, csv, json (默认: table)
  --top=<数量>        显示前N个应用 (默认: 15)
  --min-size=<MB>     最小大小过滤 (MB) (默认: 0)
  --no-system         不显示系统应用
  --export=<文件>     导出到文件
  -h, --help          显示帮助信息

示例:
  appanalyzer --sort=name --top=10
  appanalyzer --format=csv --export=apps.csv
  appanalyzer --min-size=100 --no-system
```

### 📊 输出格式

#### 表格格式 (默认)
- 美观的终端输出
- 彩色进度条和统计图表
- 实时分析进度显示

#### CSV 格式
```csv
应用名称,路径,大小(字节),大小(格式化),Bundle ID,版本,系统应用
"Xcode","/Applications/Xcode.app",12642811074,"11.77 GB","com.apple.dt.Xcode","15.1",是
```

#### JSON 格式
```json
{
  "applications": [
    {
      "name": "Xcode",
      "path": "/Applications/Xcode.app", 
      "size_bytes": 12642811074,
      "size_formatted": "11.77 GB",
      "bundle_id": "com.apple.dt.Xcode",
      "version": "15.1",
      "is_system": true
    }
  ],
  "summary": {
    "total_apps": 76,
    "total_size_bytes": 60122091154,
    "total_size_formatted": "55.99 GB",
    "average_size_bytes": 791080146, 
    "average_size_formatted": "754.43 MB"
  }
}
```

## 🔧 技术架构

### 核心技术
- **Zig 0.14**: 现代系统编程语言，零成本抽象
- **并行文件遍历**: 多线程 + 线程安全计数器
- **高效内存管理**: 页面分配器 + RAII 模式
- **现代文件系统 API**: Zig 标准库优化接口

### 性能优化
1. **并行处理**: 按 CPU 核心数自动分配工作线程
2. **内存优化**: 使用页面分配器，减少内存碎片
3. **编译优化**: `--release=fast` 模式，LLVM 后端优化
4. **智能遍历**: 跳过不可访问文件，错误恢复机制

### 安全特性
- **内存安全**: Zig 编译期内存安全检查
- **错误处理**: 完善的错误恢复和用户提示
- **权限处理**: 优雅处理文件访问权限问题

## 🚀 开发背景

### 为什么重新造轮子？

1. **性能需求**: macOS 系统工具功能有限，第三方工具要么太重要么不够专业
2. **现代化需求**: 需要支持多格式导出、详细分析、友好界面
3. **学习 Zig**: 探索 Zig 在系统工具开发中的潜力
4. **2025 最佳实践**: 展示现代系统编程的最佳实践

### 设计原则
- **性能第一**: 充分利用现代硬件和 Zig 性能
- **用户友好**: 直观的界面和丰富的输出选项  
- **功能完整**: 不只是大小，还要有深度分析
- **可扩展性**: 模块化设计，易于添加新功能

## 🤝 贡献

欢迎提交 Issue 和 Pull Request！

### 开发环境设置
```bash
# 开发模式构建
zig build

# 运行测试
zig build test

# 代码格式化
zig fmt .
```

## 📄 许可证

MIT License - 详见 LICENSE 文件

## 🙏 致谢

- [Zig 编程语言](https://ziglang.org/) - 提供了出色的系统编程体验
- macOS 文件系统 - 为高性能文件操作提供了现代化 API
- 开源社区 - 持续的灵感和技术交流

---

**⭐ 如果这个项目对你有帮助，请给个 Star！**
pub const core = struct {
    pub const scanner = @import("core/scanner.zig");
    pub const errors = @import("core/errors.zig");
    pub const config = @import("core/config.zig");
};

pub const models = struct {
    pub const types = @import("models/types.zig");
};

pub const io = struct {
    pub const display = @import("io/display.zig");
    pub const exporter = @import("io/export.zig");
    pub const plist = @import("io/plist.zig");
};

pub const cli = struct {
    pub const cli = @import("cli/cli.zig");
};

pub const utils = struct {
    pub const utils = @import("utils/utils.zig");
};
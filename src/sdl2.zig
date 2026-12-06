const builtin = @import("builtin");
const std = @import("std");
const assert = std.debug.assert;

pub const Error = error{SdlError};

pub fn makeError() error{SdlError} {
    if (getError()) |str| {
        logError(.@"error", "{s}", .{str});
    }
    return error.SdlError;
}

const sdl2 = @This();

test {
    _ = std.testing.refAllDecls(@This());
}

//--------------------------------------------------------------------------------------------------
//
// Initialization and Shutdown (SDL.h)
//
//--------------------------------------------------------------------------------------------------
pub const InitFlags = packed struct(c_int) {
    timer: bool = false,
    _: u3 = 0,
    audio: bool = false,
    video: bool = false,
    __: u3 = 0,
    joystick: bool = false,
    ___: u2 = 0,
    haptic: bool = false,
    gamecontroller: bool = false,
    events: bool = false,
    sensor: bool = false,
    ____: u4 = 0,
    noparachute: bool = false,
    _____: u11 = 0,

    pub const everything: InitFlags = .{
        .timer = true,
        .audio = true,
        .video = true,
        .events = true,
        .joystick = true,
        .haptic = true,
        .gamecontroller = true,
        .sensor = true,
    };
};

/// Initialize the SDL library.
pub fn init(flags: InitFlags) Error!void {
    if (SDL_Init(flags) < 0) return makeError();
}
extern fn SDL_Init(flags: InitFlags) Bool;

pub const quit = SDL_Quit;
extern fn SDL_Quit() void;

//--------------------------------------------------------------------------------------------------
//
// Configuration Variables (SDL_hints.h)
//
//--------------------------------------------------------------------------------------------------
pub const hint_video_external_context = "SDL_VIDEO_EXTERNAL_CONTEXT";
pub const hint_windows_dpi_awareness = "SDL_WINDOWS_DPI_AWARENESS";

/// Set a hint with normal priority.
pub fn setHint(name: [:0]const u8, value: [:0]const u8) Error!void {
    if (SDL_SetHint(name, value) == False) return makeError();
}
extern fn SDL_SetHint(name: [*:0]const u8, value: [*:0]const u8) Bool;

//--------------------------------------------------------------------------------------------------
//
// Error Handling (SDL_error.h)
//
//--------------------------------------------------------------------------------------------------

/// Get SDL error string
pub fn getError() ?[:0]const u8 {
    if (SDL_GetError()) |ptr| {
        return std.mem.sliceTo(ptr, 0);
    }
    return null;
}
extern fn SDL_GetError() ?[*:0]const u8;

//--------------------------------------------------------------------------------------------------
//
// Log Handling (SDL_log.h)
//
//--------------------------------------------------------------------------------------------------
pub const max_log_message = 4096;

/// The predefined log categories
pub const LogCategory = enum(c_int) {
    application = 0,
    @"error",
    assert,
    system,
    audio,
    video,
    render,
    input,
    @"test",
    reserved1,
    reserved2,
    reserved3,
    reserved4,
    reserved5,
    reserved6,
    reserved7,
    reserved8,
    reserved9,
    reserved10,
    custom,
    _,
};

/// The predefined log priorities
pub const LogPriority = enum(c_int) {
    verbose = 1,
    debug,
    info,
    warn,
    @"error",
    critical,
};

/// Set the priority of all log categories.
pub fn logSetAllPriority(priority: LogPriority) void {
    SDL_LogSetAllPriority(priority);
}
extern fn SDL_LogSetAllPriority(priority: LogPriority) void;

/// Set the priority of a particular log category.
pub fn logSetPriority(category: LogCategory, priority: LogPriority) void {
    SDL_LogSetPriority(@backingInt(category), priority);
}
extern fn SDL_LogSetPriority(category: c_int, priority: LogPriority) void;

/// Get the priority of a particular log category.
pub fn logGetPriority(category: LogCategory) LogPriority {
    return SDL_LogGetPriority(@backingInt(category));
}
extern fn SDL_LogGetPriority(category: c_int) LogPriority;

/// Reset all priorities to default.
pub const logResetPriorities = SDL_LogResetPriorities;
extern fn SDL_LogResetPriorities() void;

/// Log a message with SDL_LOG_CATEGORY_APPLICATION and SDL_LOG_PRIORITY_INFO.
pub fn log(comptime fmt: []const u8, args: anytype) void {
    assert(fmt.len > 0 and fmt.len < max_log_message - 1);
    var buf: [max_log_message]u8 = undefined;
    const message = std.fmt.bufPrintSentinel(&buf, fmt, args, 0) catch |err| switch (err) {
        std.fmt.BufPrintError.NoSpaceLeft => {
            SDL_LogError(
                @backingInt(LogCategory.assert),
                "(log message exceeded %d characters)",
                @as(u32, max_log_message),
            );
            return;
        },
    };
    SDL_Log(message.ptr);
}
extern fn SDL_Log(fmt: [*:0]const u8, ...) void;

/// Log a message with SDL_LOG_PRIORITY_VERBOSE.
pub fn logVerbose(category: LogCategory, comptime fmt: []const u8, args: anytype) void {
    assert(fmt.len > 0 and fmt.len < max_log_message - 1);
    var buf: [max_log_message]u8 = undefined;
    const message = std.fmt.bufPrintSentinel(&buf, fmt, args, 0) catch |err| switch (err) {
        std.fmt.BufPrintError.NoSpaceLeft => {
            SDL_LogError(
                @backingInt(LogCategory.assert),
                "(log message exceeded %d characters)",
                @as(u32, max_log_message),
            );
            return;
        },
    };
    SDL_LogVerbose(@backingInt(category), message.ptr);
}
extern fn SDL_LogVerbose(category: c_int, fmt: [*:0]const u8, ...) void;

/// Log a message with SDL_LOG_PRIORITY_DEBUG.
pub fn logDebug(category: LogCategory, comptime fmt: []const u8, args: anytype) void {
    assert(fmt.len > 0 and fmt.len < max_log_message - 1);
    var buf: [max_log_message]u8 = undefined;
    const message = std.fmt.bufPrintSentinel(&buf, fmt, args, 0) catch |err| switch (err) {
        std.fmt.BufPrintError.NoSpaceLeft => {
            SDL_LogError(
                @backingInt(LogCategory.assert),
                "(log message exceeded %d characters)",
                @as(u32, max_log_message),
            );
            return;
        },
    };
    SDL_LogDebug(@backingInt(category), message.ptr);
}
extern fn SDL_LogDebug(category: c_int, fmt: [*:0]const u8, ...) void;

/// Log a message with SDL_LOG_PRIORITY_INFO.
pub fn logInfo(category: LogCategory, comptime fmt: []const u8, args: anytype) void {
    assert(fmt.len > 0 and fmt.len < max_log_message - 1);
    var buf: [max_log_message]u8 = undefined;
    const message = std.fmt.bufPrintSentinel(&buf, fmt, args, 0) catch |err| switch (err) {
        std.fmt.BufPrintError.NoSpaceLeft => {
            SDL_LogError(
                @backingInt(LogCategory.assert),
                "(log message exceeded %d characters)",
                @as(u32, max_log_message),
            );
            return;
        },
    };
    SDL_LogInfo(@backingInt(category), message.ptr);
}
extern fn SDL_LogInfo(category: c_int, fmt: [*:0]const u8, ...) void;

/// Log a message with SDL_LOG_PRIORITY_WARN.
pub fn logWarn(category: LogCategory, comptime fmt: []const u8, args: anytype) void {
    assert(fmt.len > 0 and fmt.len < max_log_message - 1);
    var buf: [max_log_message]u8 = undefined;
    const message = std.fmt.bufPrintSentinel(&buf, fmt, args, 0) catch |err| switch (err) {
        std.fmt.BufPrintError.NoSpaceLeft => {
            SDL_LogError(
                @backingInt(LogCategory.assert),
                "(log message exceeded %d characters)",
                @as(u32, max_log_message),
            );
            return;
        },
    };
    SDL_LogWarn(@backingInt(category), message.ptr);
}
extern fn SDL_LogWarn(category: c_int, fmt: [*:0]const u8, ...) void;

/// Log a message with SDL_LOG_PRIORITY_ERROR.
pub fn logError(category: LogCategory, comptime fmt: []const u8, args: anytype) void {
    assert(fmt.len > 0 and fmt.len < max_log_message - 1);
    var buf: [max_log_message]u8 = undefined;
    const message = std.fmt.bufPrintSentinel(&buf, fmt, args, 0) catch |err| switch (err) {
        std.fmt.BufPrintError.NoSpaceLeft => {
            SDL_LogError(
                @backingInt(LogCategory.assert),
                "(log message exceeded %d characters)",
                @as(u32, max_log_message),
            );
            return;
        },
    };
    SDL_LogError(@backingInt(category), message.ptr);
}
extern fn SDL_LogError(category: c_int, fmt: [*:0]const u8, ...) void;

/// Log a message with SDL_LOG_PRIORITY_CRITICAL.
pub fn logCritical(category: LogCategory, comptime fmt: []const u8, args: anytype) void {
    assert(fmt.len > 0 and fmt.len < max_log_message - 1);
    var buf: [max_log_message]u8 = undefined;
    const message = std.fmt.bufPrintSentinel(&buf, fmt, args, 0) catch |err| switch (err) {
        std.fmt.BufPrintError.NoSpaceLeft => {
            SDL_LogError(
                @backingInt(LogCategory.assert),
                "(log message exceeded %d characters)",
                @as(u32, max_log_message),
            );
            return;
        },
    };
    SDL_LogCritical(@backingInt(category), message.ptr);
}
extern fn SDL_LogCritical(category: c_int, fmt: [*:0]const u8, ...) void;

/// Log a message with the specified category and priority.
pub fn logMessage(category: LogCategory, priority: LogPriority, comptime fmt: []const u8, args: anytype) void {
    assert(fmt.len > 0 and fmt.len < max_log_message - 1);
    var buf: [max_log_message]u8 = undefined;
    const message = std.fmt.bufPrintSentinel(&buf, fmt, args, 0) catch |err| switch (err) {
        std.fmt.BufPrintError.NoSpaceLeft => {
            SDL_LogError(
                @backingInt(LogCategory.assert),
                "(log message exceeded %d characters)",
                @as(u32, max_log_message),
            );
            return;
        },
    };
    SDL_LogMessage(@backingInt(category), priority, message.ptr);
}
extern fn SDL_LogMessage(category: c_int, priority: LogPriority, fmt: [*:0]const u8, ...) void;

/// The prototype for the log output callback function.
pub const LogOutputFunction = *const fn (
    userdata: ?*anyopaque,
    category: c_int,
    priority: LogPriority,
    message: [*c]const u8,
) callconv(.c) void;

/// Get the current log output function.
pub fn logGetOutputFunction(callback: *LogOutputFunction, userdata: *?*anyopaque) void {
    SDL_LogGetOutputFunction(callback, userdata);
}
extern fn SDL_LogGetOutputFunction(callback: *LogOutputFunction, userdata: *?*anyopaque) void;

/// Replace the default log output function with one of your own.
pub fn logSetOutputFunction(callback: LogOutputFunction, userdata: ?*anyopaque) void {
    SDL_LogSetOutputFunction(callback, userdata);
}
extern fn SDL_LogSetOutputFunction(callback: LogOutputFunction, userdata: ?*anyopaque) void;

//--------------------------------------------------------------------------------------------------
//
// Assertions (SDL_assert.h)
//
//--------------------------------------------------------------------------------------------------
// TODO

//--------------------------------------------------------------------------------------------------
//
// Querying SDL Version (SDL_version.h)
//
//--------------------------------------------------------------------------------------------------
/// Information about the version of SDL in use.
pub const Version = extern struct {
    major: u8,
    minor: u8,
    patch: u8,
};

/// Returns the linked SDL version
pub fn getVersion() Version {
    var version: Version = undefined;
    SDL_GetVersion(&version);

    return version;
}
extern fn SDL_GetVersion(version: *Version) void;

//--------------------------------------------------------------------------------------------------
//
// Display and Window Management (SDL_video.h)
//
//--------------------------------------------------------------------------------------------------
pub const DisplayID = u32;

pub const WindowID = u32;

pub const DisplayMode = extern struct {
    format: PixelFormatEnum,
    w: c_int,
    h: c_int,
    refresh_rate: c_int,
    driverdata: ?*anyopaque,
};

pub const Window = opaque {
    pub const Flags = packed struct(c_int) {
        fullscreen: bool = false,
        opengl: bool = false,
        shown: bool = false,
        hidden: bool = false,
        borderless: bool = false, // 0x10
        resizable: bool = false,
        minimized: bool = false,
        maximized: bool = false,
        mouse_grabbed: bool = false, // 0x100
        input_focus: bool = false,
        mouse_focus: bool = false,
        foreign: bool = false,
        _fullscreen_desktop: bool = false, // 0x1000
        allow_highdpi: bool = false,
        mouse_capture: bool = false,
        always_on_top: bool = false,
        skip_taskbar: bool = false, // 0x10000
        utility: bool = false,
        tooltip: bool = false,
        popup_menu: bool = false,
        keyboard_grabbed: bool = false,
        _: u7 = 0,
        vulkan: bool = false, // 0x10000000
        metal: bool = false,
        __: u2 = 0,

        pub const fullscreen_desktop: Flags = .{ .fullscreen = true, ._fullscreen_desktop = true };
        pub const input_grabbed: Flags = .{ .mouse_grabbed = true };
    };

    pub const pos_undefined = posUndefinedDisplay(0);
    pub const pos_centered = posCenteredDisplay(0);

    pub fn posUndefinedDisplay(x: c_int) c_int {
        return pos_undefined_mask | x;
    }
    pub fn posCenteredDisplay(x: c_int) c_int {
        return pos_centered_mask | x;
    }

    const pos_undefined_mask: c_int = 0x1fff_0000;
    const pos_centered_mask: c_int = 0x2fff_0000;

    pub const create = createWindow;
    pub const destroy = destroyWindow;
    pub const getDisplayMode = windowGetDisplayMode;
    pub const getPosition = windowGetPosition;
    pub const getSize = windowGetSize;
    pub const setTitle = windowSetTitle;
    pub const getSurface = getWindowSurface;
    pub const getID = windowGetID;
    pub const getFlags = windowGetFlags;
};

/// Create a window with the specified position, dimensions, and flags.
pub fn createWindow(
    title: ?[*:0]const u8,
    x: c_int,
    y: c_int,
    w: u16,
    h: u16,
    flags: Window.Flags,
) Error!*Window {
    return SDL_CreateWindow(title, x, y, @intCast(w), @intCast(h), flags) orelse return makeError();
}
extern fn SDL_CreateWindow(
    title: ?[*:0]const u8,
    x: c_int,
    y: c_int,
    w: c_int,
    h: c_int,
    flags: Window.Flags,
) ?*Window;

/// Destroy a window.
pub const destroyWindow = SDL_DestroyWindow;
extern fn SDL_DestroyWindow(window: *Window) void;

/// Get the SDL surface associated with the window.
pub fn getWindowSurface(window: *const Window) Error!*Surface {
    if (SDL_GetWindowSurface(window)) |surface| {
        return surface;
    }
    return makeError();
}
extern fn SDL_GetWindowSurface(*const Window) ?*Surface;

/// Query the display mode to use when a window is visible at fullscreen.
pub fn windowGetDisplayMode(window: *Window) Error!DisplayMode {
    var mode: DisplayMode = undefined;
    if (SDL_GetWindowDisplayMode(window, &mode) < 0) return makeError();
    return mode;
}
extern fn SDL_GetWindowDisplayMode(window: *Window, mode: *DisplayMode) c_int;

/// Get the position of a window.
pub fn windowGetPosition(window: *Window, w: ?*c_int, h: ?*c_int) void {
    SDL_GetWindowPosition(window, w, h);
}
extern fn SDL_GetWindowPosition(window: *Window, x: ?*c_int, y: ?*c_int) void;

/// Get the size of a window's client area.
pub fn windowGetSize(window: *Window, w: ?*c_int, h: ?*c_int) void {
    SDL_GetWindowSize(window, w, h);
}
extern fn SDL_GetWindowSize(window: *Window, w: ?*c_int, h: ?*c_int) void;

/// Set the title of a window.
pub fn windowSetTitle(window: *Window, title: [:0]const u8) void {
    SDL_SetWindowTitle(window, title);
}
extern fn SDL_SetWindowTitle(window: *Window, title: ?[*:0]const u8) void;

pub fn windowGetID(window: *Window) Error!WindowID {
    const id = SDL_GetWindowID(window);
    if (id == 0) return makeError();
    return id;
}

extern fn SDL_GetWindowID(window: *Window) WindowID;

pub fn windowGetFlags(window: *Window) Window.Flags {
    return SDL_GetWindowFlags(window);
}

extern fn SDL_GetWindowFlags(window: *Window) Window.Flags;

/// Get the number of video drivers compiled into SDL.
pub fn getNumVideoDrivers() Error!u16 {
    const res = SDL_GetNumVideoDrivers();
    if (res < 1) return makeError();
    return @intCast(res);
}
extern fn SDL_GetNumVideoDrivers() c_int;

/// Get the name of a built in video driver.
pub fn getVideoDriver(index: u16) ?[:0]const u8 {
    if (SDL_GetVideoDriver(@intCast(index))) |ptr| {
        return std.mem.sliceTo(ptr, 0);
    }
    return null;
}
extern fn SDL_GetVideoDriver(index: c_int) ?[*:0]const u8;

pub const gl = struct {
    pub const Context = *anyopaque;

    pub const FunctionPointer = ?*const anyopaque;

    pub const Attr = enum(c_int) {
        red_size,
        green_size,
        blue_size,
        alpha_size,
        buffer_size,
        doublebuffer,
        depth_size,
        stencil_size,
        accum_red_size,
        accum_green_size,
        accum_blue_size,
        accum_alpha_size,
        stereo,
        multisamplebuffers,
        multisamplesamples,
        accelerated_visual,
        retained_backing,
        context_major_version,
        context_minor_version,
        context_egl,
        context_flags,
        context_profile_mask,
        share_with_current_context,
        framebuffer_srgb_capable,
        context_release_behavior,
        context_reset_notification,
        context_no_error,
        floatbuffers,
    };

    pub const Profile = enum(c_int) {
        core = 0x0001,
        compatibility = 0x0002,
        es = 0x0004,
    };

    pub const ContextFlags = packed struct(u32) {
        debug: bool = false,
        forward_compatible: bool = false,
        robust_access: bool = false,
        reset_isolation: bool = false,
        _: i28 = 0,
    };

    pub const ContextReleaseFlags = packed struct(u32) {
        flush: bool = false,
        _: i31 = 0,
    };

    pub const ContextResetNotification = enum(c_int) {
        no_notification = 0x0000,
        lose_context = 0x0001,
    };

    pub fn setAttribute(attr: Attr, value: c_int) Error!void {
        if (SDL_GL_SetAttribute(attr, value) < 0) return makeError();
    }
    extern fn SDL_GL_SetAttribute(attr: Attr, value: c_int) c_int;

    pub fn getAttribute(attr: Attr) Error!c_int {
        var value: c_int = undefined;
        if (SDL_GL_GetAttribute(attr, &value) < 0) return makeError();
        return value;
    }
    extern fn SDL_GL_GetAttribute(attr: Attr, value: *c_int) c_int;

    pub fn setSwapInterval(interval: c_int) Error!void {
        if (SDL_GL_SetSwapInterval(interval) < 0) return makeError();
    }
    extern fn SDL_GL_SetSwapInterval(interval: c_int) c_int;

    pub const getSwapInterval = SDL_GL_GetSwapInterval;
    extern fn SDL_GL_GetSwapInterval() c_int;

    pub const swapWindow = SDL_GL_SwapWindow;
    extern fn SDL_GL_SwapWindow(window: *Window) void;

    pub fn getProcAddress(proc: [*:0]const u8) callconv(.c) FunctionPointer {
        return SDL_GL_GetProcAddress(proc);
    }
    extern fn SDL_GL_GetProcAddress(proc: ?[*:0]const u8) callconv(.c) FunctionPointer;

    pub fn isExtensionSupported(extension: [:0]const u8) bool {
        return SDL_GL_ExtensionSupported(extension) == True;
    }
    extern fn SDL_GL_ExtensionSupported(extension: ?[*:0]const u8) Bool;

    pub fn createContext(window: *Window) Error!Context {
        return SDL_GL_CreateContext(window) orelse return makeError();
    }
    extern fn SDL_GL_CreateContext(window: *Window) ?Context;

    pub fn makeCurrent(window: *Window, context: Context) Error!void {
        if (SDL_GL_MakeCurrent(window, context) < 0) return makeError();
    }
    extern fn SDL_GL_MakeCurrent(window: *Window, context: Context) c_int;

    pub const deleteContext = SDL_GL_DeleteContext;
    extern fn SDL_GL_DeleteContext(context: Context) void;

    pub const getDrawableSize = SDL_GL_GetDrawableSize;
    extern fn SDL_GL_GetDrawableSize(window: *Window, w: ?*c_int, h: ?*c_int) void;
};

//--------------------------------------------------------------------------------------------------
//
// 2D Accelerated Rendering (SDL_render.h)
//
//--------------------------------------------------------------------------------------------------
pub const TextureAccess = enum(c_int) {
    static,
    streaming,
    target,
};

/// An efficient driver-specific representation of pixel data
pub const Texture = opaque {
    pub const query = queryTexture;
    pub const lock = lockTexture;
    pub const unlock = unlockTexture;
    pub const update = updateTexture;
    pub const destroy = destroyTexture;
    pub const setColorMod = setTextureColorMod;
    pub const setAlphaMod = setTextureAlphaMod;
    pub const setBlendMode = setTextureBlendMode;
};

/// Set an additional color value multiplied into render copy operations.
pub fn setTextureBlendMode(
    texture: *Texture,
    blendMode: BlendMode,
) !void {
    if (SDL_SetTextureBlendMode(texture, blendMode) != 0) {
        return makeError();
    }
}
extern fn SDL_SetTextureBlendMode(
    texture: *Texture,
    blendMode: BlendMode,
) c_int;

/// Set an additional color value multiplied into render copy operations.
pub fn setTextureColorMod(
    texture: *Texture,
    r: u8,
    g: u8,
    b: u8,
) !void {
    if (SDL_SetTextureColorMod(texture, r, g, b) != 0) {
        return makeError();
    }
}
extern fn SDL_SetTextureColorMod(
    texture: *Texture,
    r: u8,
    g: u8,
    b: u8,
) c_int;

/// Set an additional alpha value multiplied into render copy operations.
pub fn setTextureAlphaMod(
    texture: *Texture,
    alpha: u8,
) !void {
    if (SDL_SetTextureAlphaMod(texture, alpha) != 0) {
        return makeError();
    }
}
extern fn SDL_SetTextureAlphaMod(
    texture: *Texture,
    alpha: u8,
) c_int;

/// Query the attributes of a texture.
pub fn queryTexture(
    texture: *Texture,
    format: ?*PixelFormatEnum,
    access: ?*TextureAccess,
    w: ?*c_int,
    h: ?*c_int,
) !void {
    if (SDL_QueryTexture(texture, format, access, w, h) != 0) {
        return makeError();
    }
}
extern fn SDL_QueryTexture(
    texture: *Texture,
    format: ?*PixelFormatEnum,
    access: ?*TextureAccess,
    w: ?*c_int,
    h: ?*c_int,
) c_int;

/// Lock a portion of the texture for write-only pixel access.
pub fn lockTexture(texture: *Texture, rect: ?*Rect) !struct {
    pixels: [*]u8,
    pitch: c_int,
} {
    var pixels: *anyopaque = undefined;
    var pitch: c_int = undefined;
    if (SDL_LockTexture(texture, rect, &pixels, &pitch) != 0) {
        return makeError();
    }
    return .{
        .pixels = @ptrCast(pixels),
        .pitch = pitch,
    };
}
extern fn SDL_LockTexture(
    texture: *Texture,
    rect: ?*Rect,
    pixels: **anyopaque,
    pitch: *c_int,
) c_int;

/// Unlock a texture, uploading the changes to video memory, if needed.
pub fn unlockTexture(texture: *Texture) void {
    SDL_UnlockTexture(texture);
}
extern fn SDL_UnlockTexture(texture: *Texture) void;

// Update the given texture rectangle with new pixel data.
pub fn updateTexture(
    texture: *Texture,
    rect: ?*Rect,
    pixels: *anyopaque,
    pitch: c_int,
) Error!void {
    if (SDL_UpdateTexture(texture, rect, pixels, pitch) < 0) return makeError();
}
extern fn SDL_UpdateTexture(
    texture: *Texture,
    rect: ?*Rect,
    pixels: *anyopaque,
    pitch: c_int,
) c_int;

/// Destroy the specified texture.
pub fn destroyTexture(tex: *Texture) void {
    SDL_DestroyTexture(tex);
}
extern fn SDL_DestroyTexture(texture: ?*Texture) void;

pub const Vertex = extern struct {
    position: FPoint,
    color: Color,
    tex_coord: FPoint,
};

pub const BlendMode = enum(c_int) {
    none = 0x00000000,
    blend = 0x00000001,
    add = 0x00000002,
    mod = 0x00000004,
    multiply = 0x00000008,
    invalid = 0x7fffffff,
};

pub const ScaleMode = enum(c_int) {
    nearest = 0x0000,
    linear = 0x0001,
    best = 0x0002,
};

pub const RendererFlip = enum(c_int) {
    none = 0x0000,
    horizontal = 0x0001,
    vertical = 0x0002,
    both = 0x0003,
};

pub const RendererInfo = extern struct {
    name: [*c]const u8,
    flags: u32,
    num_texture_formats: u32,
    texture_formats: [16]u32,
    max_texture_width: c_int,
    max_texture_height: c_int,
};

pub const Renderer = opaque {
    pub const Flags = packed struct(u32) {
        software: bool = false,
        accelerated: bool = false,
        present_vsync: bool = false,
        target_texture: bool = false,
        _: u28 = 0,
    };
    pub const create = createRenderer;
    pub const destroy = destroyRenderer;
    pub const clear = renderClear;
    pub const present = renderPresent;
    pub const copy = renderCopy;
    pub const copyF = renderCopyF;
    pub const copyEx = renderCopyEx;
    pub const copyExF = renderCopyExF;
    pub const setScale = renderSetScale;
    pub const drawLine = renderDrawLine;
    pub const drawLineF = renderDrawLineF;
    pub const drawPoint = renderDrawPoint;
    pub const drawPointF = renderDrawPointF;
    pub const fillRect = renderFillRect;
    pub const fillRectF = renderFillRectF;
    pub const drawRect = renderDrawRect;
    pub const drawRectF = renderDrawRectF;
    pub const renderGeometry = sdl2.renderGeometry;
    pub const getDrawColor = getRenderDrawColor;
    pub const setDrawColor = setRenderDrawColor;
    pub const setDrawColorRGB = setRenderDrawColorRGB;
    pub const setDrawColorRGBA = setRenderDrawColorRGBA;
    pub const getDrawBlendMode = getRenderDrawBlendMode;
    pub const setDrawBlendMode = setRenderDrawBlendMode;
    pub const getOutputSize = getRendererOutputSize;
    pub const createTexture = sdl2.createTexture;
    pub const createTextureFromSurface = sdl2.createTextureFromSurface;
    pub const createRGBSurfaceWithFormatFrom = sdl2.createRGBSurfaceWithFormatFrom;
    pub const getInfo = getRendererInfo;
    pub const isClipEnabled = renderIsClipEnabled;
    pub const getClipRect = renderGetClipRect;
    pub const setClipRect = renderSetClipRect;
    pub const getLogicalSize = renderGetLogicalSize;
    pub const setLogicalSize = renderSetLogicalSize;
    pub const getViewport = renderGetViewport;
    pub const setViewport = renderSetViewport;
    pub const setTarget = setRenderTarget;
    pub const readPixels = renderReadPixels;
};

/// Create a 2D rendering context for a window.
pub fn createRenderer(window: *Window, maybe_index: ?u32, flags: Renderer.Flags) Error!*Renderer {
    if (maybe_index) |index| {
        assert(index < std.math.maxInt(c_int));
        return SDL_CreateRenderer(window, @intCast(index), flags) orelse makeError();
    } else {
        return SDL_CreateRenderer(window, -1, flags) orelse makeError();
    }
}
extern fn SDL_CreateRenderer(window: *Window, index: c_int, flags: Renderer.Flags) ?*Renderer;

/// Destroy the rendering context for a window and free associated textures.
pub const destroyRenderer = SDL_DestroyRenderer;
extern fn SDL_DestroyRenderer(r: *Renderer) void;

/// Clear the current rendering target with the drawing color.
pub fn renderClear(r: *Renderer) !void {
    if (SDL_RenderClear(r) < 0) return makeError();
}
extern fn SDL_RenderClear(r: *Renderer) Bool;

/// Update the screen with any rendering performed since the previous call.
pub const renderPresent = SDL_RenderPresent;
extern fn SDL_RenderPresent(r: *Renderer) void;

/// Copy a portion of the texture to the current rendering target.
pub fn renderCopy(
    r: *Renderer,
    tex: *Texture,
    src: ?*const Rect,
    dst: ?*const Rect,
) Error!void {
    if (SDL_RenderCopy(r, tex, src, dst) < 0) return makeError();
}
extern fn SDL_RenderCopy(
    r: *Renderer,
    t: *Texture,
    srcrect: ?*const Rect,
    dstrect: ?*const Rect,
) c_int;

/// Copy a portion of the texture to the current rendering target at subpixel precision.
pub fn renderCopyF(
    r: *Renderer,
    tex: *Texture,
    src: ?*const Rect,
    dst: ?*const FRect,
) Error!void {
    if (SDL_RenderCopyF(r, tex, src, dst) < 0) return makeError();
}
extern fn SDL_RenderCopyF(
    r: *Renderer,
    t: *Texture,
    srcrect: ?*const Rect,
    dstrect: ?*const FRect,
) c_int;

/// Copy a portion of the texture to the current rendering, with optional rotation and flipping.
pub fn renderCopyEx(
    r: *Renderer,
    tex: *Texture,
    src: ?*const Rect,
    dst: ?*const Rect,
    angle: f64,
    center: ?*const Point,
    flip: RendererFlip,
) Error!void {
    if (SDL_RenderCopyEx(r, tex, src, dst, angle, center, flip) < 0) return makeError();
}
extern fn SDL_RenderCopyEx(
    r: *Renderer,
    t: *Texture,
    srcrect: ?*const Rect,
    dstrect: ?*const Rect,
    angle: f64,
    center: ?*const Point,
    flip: RendererFlip,
) c_int;

/// Copy a portion of the source texture to the current rendering target, with rotation and flipping, at subpixel precision.
pub fn renderCopyExF(
    r: *Renderer,
    tex: *Texture,
    src: ?*const Rect,
    dst: ?*const FRect,
    angle: f64,
    center: ?*const FPoint,
    flip: RendererFlip,
) Error!void {
    if (SDL_RenderCopyExF(r, tex, src, dst, angle, center, flip) < 0) {
        return makeError();
    }
}
extern fn SDL_RenderCopyExF(
    r: *Renderer,
    t: *Texture,
    srcrect: ?*const Rect,
    dstrect: ?*const FRect,
    angle: f64,
    center: ?*const FPoint,
    flip: RendererFlip,
) c_int;

/// Set the drawing scale for rendering on the current target.
pub fn renderSetScale(r: *Renderer, x: f32, y: f32) Error!void {
    if (SDL_RenderSetScale(r, x, y) > 0) return makeError();
}
extern fn SDL_RenderSetScale(renderer: *Renderer, scaleX: f32, scaleY: f32) c_int;

/// Draw a line on the current rendering target.
pub fn renderDrawLine(r: *Renderer, x0: c_int, y0: c_int, x1: c_int, y1: c_int) Error!void {
    if (SDL_RenderDrawLine(r, x0, y0, x1, y1) < 0) return makeError();
}
extern fn SDL_RenderDrawLine(renderer: *Renderer, x1: c_int, y1: c_int, x2: c_int, y2: c_int) c_int;

/// Draw a line on the current rendering target.
pub fn renderDrawLineF(r: *Renderer, x0: f32, y0: f32, x1: f32, y1: f32) Error!void {
    if (SDL_RenderDrawLineF(r, x0, y0, x1, y1) < 0) return makeError();
}
extern fn SDL_RenderDrawLineF(renderer: *Renderer, x1: f32, y1: f32, x2: f32, y2: f32) c_int;

/// Draw a point on the current rendering target.
pub fn renderDrawPoint(r: *Renderer, x: c_int, y: c_int) Error!void {
    if (SDL_RenderDrawPoint(r, x, y) < 0) return makeError();
}
extern fn SDL_RenderDrawPoint(renderer: *Renderer, x: c_int, y: c_int) c_int;

/// Draw a point on the current rendering target at subpixel precision.
pub fn renderDrawPointF(r: *Renderer, x: f32, y: f32) Error!void {
    if (SDL_RenderDrawPointF(r, x, y) < 0) return makeError();
}
extern fn SDL_RenderDrawPointF(renderer: *Renderer, x: f32, y: f32) c_int;

/// Fill a rectangle on the current rendering target with the drawing color.
pub fn renderFillRect(r: *Renderer, rect: Rect) Error!void {
    if (SDL_RenderFillRect(r, &rect) < 0) return makeError();
}
extern fn SDL_RenderFillRect(renderer: ?*Renderer, rect: *const Rect) c_int;

/// Fill a rectangle on the current rendering target with the drawing color at subpixel precision.
pub fn renderFillRectF(r: *Renderer, rect: FRect) Error!void {
    if (SDL_RenderFillRectF(r, &rect) < 0) return makeError();
}
extern fn SDL_RenderFillRectF(renderer: *Renderer, rect: *const FRect) c_int;

/// Draw a rectangle on the current rendering target.
pub fn renderDrawRect(r: *Renderer, rect: Rect) Error!void {
    if (SDL_RenderDrawRect(r, &rect) < 0) return makeError();
}
extern fn SDL_RenderDrawRect(renderer: *Renderer, rect: *const Rect) c_int;

/// Draw a rectangle on the current rendering target at subpixel precision.
pub fn renderDrawRectF(r: *Renderer, rect: FRect) Error!void {
    if (SDL_RenderDrawRectF(r, &rect) < 0) return makeError();
}
extern fn SDL_RenderDrawRectF(renderer: *Renderer, rect: *const FRect) c_int;

/// Render a list of triangles, optionally using a texture and indices into the vertex array Color and alpha modulation is done per vertex (SDL_SetTextureColorMod and SDL_SetTextureAlphaMod are ignored).
pub fn renderGeometry(
    r: *Renderer,
    tex: ?*const Texture,
    vertices: []const Vertex,
    indices: ?[]const c_int,
) Error!void {
    if (SDL_RenderGeometry(
        r,
        tex,
        vertices.ptr,
        @as(c_int, @intCast(vertices.len)),
        if (indices) |idx| @as([*]const c_int, @ptrCast(idx.ptr)) else null,
        if (indices) |idx| @as(c_int, @intCast(idx.len)) else 0,
    ) < 0)
        return makeError();
}
extern fn SDL_RenderGeometry(
    renderer: *Renderer,
    texture: ?*const Texture,
    vertices: [*c]const Vertex,
    num_vertices: c_int,
    indices: [*c]const c_int,
    num_indices: c_int,
) c_int;

/// Get the color used for drawing operations (Rect, Line and Clear).
pub fn getRenderDrawColor(renderer: *const Renderer) Error!Color {
    var color: Color = undefined;
    if (SDL_GetRenderDrawColor(renderer, &color.r, &color.g, &color.b, &color.a) < 0) {
        return makeError();
    }
    return color;
}
extern fn SDL_GetRenderDrawColor(renderer: *const Renderer, r: *u8, g: *u8, b: *u8, a: *u8) c_int;

/// Set the color used for drawing operations (Rect, Line and Clear).
pub fn setRenderDrawColor(renderer: *Renderer, color: Color) Error!void {
    if (SDL_SetRenderDrawColor(renderer, color.r, color.g, color.b, color.a) < 0) {
        return makeError();
    }
}

/// Set the color used for drawing operations (Rect, Line and Clear).
pub fn setRenderDrawColorRGB(renderer: *Renderer, r: u8, g: u8, b: u8) Error!void {
    if (SDL_SetRenderDrawColor(renderer, r, g, b, 255) < 0) return makeError();
}

/// Set the color used for drawing operations (Rect, Line and Clear).
pub fn setRenderDrawColorRGBA(renderer: *Renderer, r: u8, g: u8, b: u8, a: u8) Error!void {
    if (SDL_SetRenderDrawColor(renderer, r, g, b, a) < 0) return makeError();
}
extern fn SDL_SetRenderDrawColor(renderer: *Renderer, r: u8, g: u8, b: u8, a: u8) c_int;

/// Get the blend mode used for drawing operations.
pub fn getRenderDrawBlendMode(r: *const Renderer) Error!BlendMode {
    var blend_mode: BlendMode = undefined;
    if (SDL_GetRenderDrawBlendMode(r, &blend_mode) < 0) return makeError();
    return blend_mode;
}
extern fn SDL_GetRenderDrawBlendMode(renderer: *const Renderer, blendMode: *BlendMode) c_int;

/// Set the blend mode used for drawing operations (Fill and Line).
pub fn setRenderDrawBlendMode(r: *Renderer, blend_mode: BlendMode) Error!void {
    if (SDL_SetRenderDrawBlendMode(r, blend_mode) < 0) return makeError();
}
extern fn SDL_SetRenderDrawBlendMode(renderer: *Renderer, blendMode: BlendMode) c_int;

/// Get the output size in pixels of a rendering context.
pub fn getRendererOutputSize(renderer: *const Renderer, w: ?*c_int, h: ?*c_int) Error!void {
    if (SDL_GetRendererOutputSize(renderer, w, h) < 0) return makeError();
}
extern fn SDL_GetRendererOutputSize(renderer: *const Renderer, w: ?*c_int, h: ?*c_int) c_int;

/// Create a texture for a rendering context.
pub fn createTexture(
    renderer: *Renderer,
    format: PixelFormatEnum,
    access: TextureAccess,
    width: c_int,
    height: c_int,
) Error!*Texture {
    return SDL_CreateTexture(renderer, format, access, width, height) orelse makeError();
}
extern fn SDL_CreateTexture(
    renderer: *Renderer,
    format: PixelFormatEnum,
    access: TextureAccess,
    w: c_int,
    h: c_int,
) ?*Texture;

/// Create a texture from an existing surface.
pub fn createTextureFromSurface(renderer: *Renderer, surface: *Surface) Error!*Texture {
    return SDL_CreateTextureFromSurface(renderer, surface) orelse makeError();
}
extern fn SDL_CreateTextureFromSurface(renderer: *Renderer, surface: *Surface) ?*Texture;

/// Get information about a rendering context.
pub fn getRendererInfo(r: *const Renderer) Error!RendererInfo {
    var result: RendererInfo = undefined;
    if (SDL_GetRendererInfo(r, &result) < 0) return makeError();
    return result;
}
extern fn SDL_GetRendererInfo(renderer: *const Renderer, info: *RendererInfo) c_int;

/// Get whether clipping is enabled on the given renderer.
pub fn renderIsClipEnabled(renderer: *const Renderer) bool {
    return SDL_RenderIsClipEnabled(renderer) == True;
}
pub extern fn SDL_RenderIsClipEnabled(renderer: *const Renderer) Bool;

/// Get the clip rectangle for the current target.
pub fn renderGetClipRect(r: *const Renderer) Rect {
    var clip_rect: Rect = undefined;
    SDL_RenderGetClipRect(r, &clip_rect);
    return clip_rect;
}
extern fn SDL_RenderGetClipRect(renderer: *const Renderer, rect: ?*Rect) void;

/// Set the clip rectangle for rendering on the specified target.
pub fn renderSetClipRect(r: *Renderer, clip_rect: ?*const Rect) Error!void {
    if (SDL_RenderSetClipRect(r, clip_rect) < 0) return makeError();
}
extern fn SDL_RenderSetClipRect(renderer: *Renderer, rect: ?*const Rect) c_int;

/// Set a device independent resolution for rendering.
pub const renderGetLogicalSize = SDL_RenderGetLogicalSize;
extern fn SDL_RenderGetLogicalSize(renderer: *const Renderer, w: ?*c_int, h: ?*c_int) void;

/// Set a device independent resolution for rendering.
pub fn renderSetLogicalSize(r: *Renderer, w: c_int, h: c_int) Error!void {
    if (SDL_RenderSetLogicalSize(r, w, h) < 0) return makeError();
}
extern fn SDL_RenderSetLogicalSize(renderer: *Renderer, w: c_int, h: c_int) c_int;

/// Get the drawing area for the current target.
pub fn renderGetViewport(r: *const Renderer) Rect {
    var result: Rect = undefined;
    SDL_RenderGetViewport(r, &result);
    return result;
}
extern fn SDL_RenderGetViewport(renderer: *const Renderer, rect: *Rect) void;

/// Set the drawing area for rendering on the current target.
pub fn renderSetViewport(renderer: *Renderer, maybe_rect: ?*const Rect) Error!void {
    if (SDL_RenderSetViewport(renderer, maybe_rect) != 0) {
        return makeError();
    }
}
extern fn SDL_RenderSetViewport(renderer: *Renderer, rect: ?*const Rect) c_int;

/// Set a texture as the current rendering target.
pub fn setRenderTarget(r: *Renderer, tex: ?*const Texture) Error!void {
    if (SDL_SetRenderTarget(r, tex) < 0) return makeError();
}
extern fn SDL_SetRenderTarget(renderer: *Renderer, texture: ?*const Texture) c_int;

/// Read pixels from the current rendering target to an array of pixels.
pub fn renderReadPixels(
    renderer: *const Renderer,
    rect: ?*const Rect,
    format: PixelFormatEnum,
    pixels: [*]u8,
    pitch: c_int,
) Error!void {
    if (SDL_RenderReadPixels(renderer, rect, format, pixels, pitch) < 0) {
        return makeError();
    }
}
extern fn SDL_RenderReadPixels(
    renderer: *const Renderer,
    rect: ?*const Rect,
    format: PixelFormatEnum,
    pixels: ?*anyopaque,
    pitch: c_int,
) c_int;

/// Create a window and default renderer.
pub fn createWindowAndRenderer(
    width: u32,
    height: u32,
    window_flags: Window.Flags,
    window: **Window,
    renderer: **Renderer,
) Error!void {
    if (SDL_CreateWindowAndRenderer(
        @bitCast(width),
        @bitCast(height),
        window_flags,
        @ptrCast(window),
        @ptrCast(renderer),
    ) != 0) return makeError();
}
extern fn SDL_CreateWindowAndRenderer(
    width: c_int,
    height: c_int,
    window_flags: Window.Flags,
    window: ?*?*Window,
    renderer: ?*?*Renderer,
) c_int;

//--------------------------------------------------------------------------------------------------
//
// Pixel Formats and Conversion Routines (SDL_pixels.h)
//
//--------------------------------------------------------------------------------------------------
pub const PixelType = enum(c_int) {
    none = 0,
    index1,
    index4,
    index8,
    packed8,
    packed16,
    packed32,
    arrayu8,
    arrayu16,
    arrayu32,
    arrayf16,
    arrayf32,
};
pub const BitmapOrder = enum(c_int) {
    none = 0,
    @"4321",
    @"1234",
};
pub const PackedOrder = enum(c_int) {
    none = 0,
    xrgb,
    rgbx,
    argb,
    rgba,
    xbgr,
    bgrx,
    abgr,
    bgra,
};
pub const ArrayOrder = enum(c_int) {
    none = 0,
    rgb,
    rgba,
    argb,
    bgr,
    bgra,
    abgr,
};
pub const PackedLayout = enum(c_int) {
    none = 0,
    @"332",
    @"4444",
    @"1555",
    @"5551",
    @"565",
    @"8888",
    @"2101010",
    @"1010102",
};
fn definePixelFormatEnum(
    _type: PixelType,
    order: anytype,
    layout: u32,
    bits: u32,
    bytes: u32,
) u32 {
    switch (_type) {
        .index1, .index4, .index8 => {
            assert(@TypeOf(order) == BitmapOrder);
        },
        .packed8, .packed16, .packed32 => {
            assert(@TypeOf(order) == PackedOrder);
        },
        .arrayu8, .arrayu16, .arrayu32, .arrayf16, .arrayf32 => {
            assert(@TypeOf(order) == ArrayOrder);
        },
        .none => unreachable,
    }
    return ((1 << 28) | ((@backingInt(_type)) << 24) | ((@backingInt(order)) << 20) |
        ((layout) << 16) | ((bits) << 8) | ((bytes) << 0));
}
pub const PixelFormatEnum = enum(u32) {
    index1lsb = definePixelFormatEnum(.index1, BitmapOrder.@"4321", 0, 1, 0),
    index1msb = definePixelFormatEnum(.index1, BitmapOrder.@"1234", 0, 1, 0),
    index4lsb = definePixelFormatEnum(.index4, BitmapOrder.@"4321", 0, 4, 0),
    index4msb = definePixelFormatEnum(.index4, BitmapOrder.@"1234", 0, 4, 0),
    index8 = definePixelFormatEnum(.index8, BitmapOrder.none, 0, 8, 1),
    rgb332 = definePixelFormatEnum(.packed8, PackedOrder.xrgb, @backingInt(PackedLayout.@"332"), 8, 1),
    xrgb4444 = definePixelFormatEnum(.packed16, PackedOrder.xrgb, @backingInt(PackedLayout.@"4444"), 12, 2),
    xbgr4444 = definePixelFormatEnum(.packed16, PackedOrder.xbgr, @backingInt(PackedLayout.@"4444"), 12, 2),
    xrgb1555 = definePixelFormatEnum(.packed16, PackedOrder.xrgb, @backingInt(PackedLayout.@"1555"), 15, 2),
    xbgr1555 = definePixelFormatEnum(.packed16, PackedOrder.xbgr, @backingInt(PackedLayout.@"1555"), 15, 2),
    argb4444 = definePixelFormatEnum(.packed16, PackedOrder.argb, @backingInt(PackedLayout.@"4444"), 16, 2),
    rgba4444 = definePixelFormatEnum(.packed16, PackedOrder.rgba, @backingInt(PackedLayout.@"4444"), 16, 2),
    abgr4444 = definePixelFormatEnum(.packed16, PackedOrder.abgr, @backingInt(PackedLayout.@"4444"), 16, 2),
    bgra4444 = definePixelFormatEnum(.packed16, PackedOrder.bgra, @backingInt(PackedLayout.@"4444"), 16, 2),
    argb1555 = definePixelFormatEnum(.packed16, PackedOrder.argb, @backingInt(PackedLayout.@"1555"), 16, 2),
    rgba5551 = definePixelFormatEnum(.packed16, PackedOrder.rgba, @backingInt(PackedLayout.@"5551"), 16, 2),
    abgr1555 = definePixelFormatEnum(.packed16, PackedOrder.abgr, @backingInt(PackedLayout.@"1555"), 16, 2),
    bgra5551 = definePixelFormatEnum(.packed16, PackedOrder.bgra, @backingInt(PackedLayout.@"5551"), 16, 2),
    rgb565 = definePixelFormatEnum(.packed16, PackedOrder.xrgb, @backingInt(PackedLayout.@"565"), 16, 2),
    bgr565 = definePixelFormatEnum(.packed16, PackedOrder.xbgr, @backingInt(PackedLayout.@"565"), 16, 2),
    rgb24 = definePixelFormatEnum(.arrayu8, ArrayOrder.rgb, 0, 24, 3),
    bgr24 = definePixelFormatEnum(.arrayu8, ArrayOrder.bgr, 0, 24, 3),
    xrgb8888 = definePixelFormatEnum(.packed32, PackedOrder.xrgb, @backingInt(PackedLayout.@"8888"), 24, 4),
    rgbx8888 = definePixelFormatEnum(.packed32, PackedOrder.rgbx, @backingInt(PackedLayout.@"8888"), 24, 4),
    xbgr8888 = definePixelFormatEnum(.packed32, PackedOrder.xbgr, @backingInt(PackedLayout.@"8888"), 24, 4),
    bgrx8888 = definePixelFormatEnum(.packed32, PackedOrder.bgrx, @backingInt(PackedLayout.@"8888"), 24, 4),
    argb8888 = definePixelFormatEnum(.packed32, PackedOrder.argb, @backingInt(PackedLayout.@"8888"), 32, 4),
    rgba8888 = definePixelFormatEnum(.packed32, PackedOrder.rgba, @backingInt(PackedLayout.@"8888"), 32, 4),
    abgr8888 = definePixelFormatEnum(.packed32, PackedOrder.abgr, @backingInt(PackedLayout.@"8888"), 32, 4),
    bgra8888 = definePixelFormatEnum(.packed32, PackedOrder.bgra, @backingInt(PackedLayout.@"8888"), 32, 4),
    argb2101010 = definePixelFormatEnum(.packed32, PackedOrder.argb, @backingInt(PackedLayout.@"2101010"), 32, 4),
};

pub const Color = extern struct {
    r: u8,
    g: u8,
    b: u8,
    a: u8,
};

//--------------------------------------------------------------------------------------------------
//
// Rectangle Functions (SDL_rect.h)
//
//--------------------------------------------------------------------------------------------------
pub const Rect = extern struct {
    x: c_int,
    y: c_int,
    w: c_int,
    h: c_int,
    pub const hasIntersection = sdl2.hasIntersection;
    pub const intersectRect = sdl2.intersectRect;
    pub const intersectRectAndLine = sdl2.intersectRectAndLine;
};

/// Determine whether two rectangles intersect.
pub fn hasIntersection(a: *const Rect, b: *const Rect) bool {
    return SDL_HasIntersection(a, b) == True;
}
extern fn SDL_HasIntersection(a: *const Rect, b: *const Rect) Bool;

/// Calculate the intersection of a rectangle and line segment.
pub fn intersectRect(a: *const Rect, b: *const Rect, result: *Rect) bool {
    return SDL_IntersectRect(a, b, result) == True;
}
extern fn SDL_IntersectRect(a: *const Rect, b: *const Rect, result: *Rect) Bool;

/// Calculate the intersection of a rectangle and line segment.
pub fn intersectRectAndLine(rect: *const Rect, x1: *c_int, y1: *c_int, x2: *c_int, y2: *c_int) bool {
    return SDL_IntersectRectAndLine(rect, x1, y1, x2, y2) == True;
}
extern fn SDL_IntersectRectAndLine(r: *const Rect, x1: *c_int, y1: *c_int, x2: *c_int, y2: *c_int) Bool;

pub const FRect = extern struct {
    x: f32,
    y: f32,
    w: f32,
    h: f32,
    pub const hasIntersection = hasIntersectionF;
    pub const intersectRect = intersectFRect;
    pub const intersectRectAndLine = intersectFRectAndLine;
};

/// Determine whether two rectangles intersect with float precision.
pub fn hasIntersectionF(a: *const FRect, b: *const FRect) bool {
    return SDL_HasIntersectionF(a, b) == True;
}
extern fn SDL_HasIntersectionF(a: *const FRect, b: *const FRect) Bool;

/// Calculate the intersection of two rectangles.
pub fn intersectFRect(a: *const FRect, b: *const FRect, result: *FRect) bool {
    return SDL_IntersectFRect(a, b, result) == True;
}
extern fn SDL_IntersectFRect(a: *const FRect, b: *const FRect, result: *FRect) Bool;

/// Calculate the intersection of a rectangle and line segment with float precision.
pub fn intersectFRectAndLine(rect: *const FRect, x1: *f32, y1: *f32, x2: *f32, y2: *f32) bool {
    return SDL_IntersectFRectAndLine(rect, x1, y1, x2, y2) == True;
}
extern fn SDL_IntersectFRectAndLine(r: *const FRect, x1: *f32, y1: *f32, x2: *f32, y2: *f32) Bool;

pub const Point = extern struct { x: c_int, y: c_int };

const FPoint = extern struct { x: f32, y: f32 };

//--------------------------------------------------------------------------------------------------
//
// Surface Creation and Simple Drawing (SDL_surface.h)
//
//--------------------------------------------------------------------------------------------------
pub const SurfaceFlags = packed struct(u32) {
    /// Surface uses preallocated memory
    prealloc: bool = false,

    /// Surface is RLE encoded
    rleaccel: bool = false,

    /// Surface is referenced internally
    dontfree: bool = false,

    /// Surface uses aligned memory
    simd_aligned: bool = false,

    /// DO NOT WRITE
    _: u28 = 0,

    /// Just here for compatibility
    pub const swsurface: SurfaceFlags = .{
        .prealloc = false,
        .rleaccel = false,
        .dontfree = false,
        .simd_aligned = false,
    };

    // confirmation that memory layout is correct
    comptime {
        assert(@backingInt(SurfaceFlags.swsurface) == 0x00000000);
        assert(@backingInt(SurfaceFlags{ .prealloc = true }) == 0x00000001);
        assert(@backingInt(SurfaceFlags{ .rleaccel = true }) == 0x00000002);
        assert(@backingInt(SurfaceFlags{ .dontfree = true }) == 0x00000004);
        assert(@backingInt(SurfaceFlags{ .simd_aligned = true }) == 0x00000008);
    }
};

pub const Surface = extern struct {
    /// Read-only
    flags: SurfaceFlags,

    /// Read-only
    format: ?*anyopaque,
    // TODO: not really opaque, has type defined at
    // https://wiki.libsdl.org/SDL2/SDL_PixelFormat

    /// Read-only
    w: c_int,

    /// Read-only
    h: c_int,

    /// Read-only
    pitch: c_int,

    /// Read-write
    pixels: ?*anyopaque,

    /// Application data associated with the surface (Read-write)
    userdata: ?*anyopaque,

    /// information needed for surfaces requiring locks (Read-only)
    locked: c_int,

    /// list of BlitMap that hold a reference to this surface (Private)
    list_blitmap: ?*anyopaque,

    /// clipping information (Read-only)
    clip_rect: Rect,

    /// info for fast blit mapping to other surfaces (Private)
    map: ?*anyopaque,

    /// Reference count -- used when freeing surface (Read-mostly)
    refcount: c_int,

    // creation
    pub const createRgb = createRGBSurface;
    pub const createRgbWithFormat = createRGBSurfaceWithFormat;
    pub const createRgbFrom = createRGBSurfaceFrom;
    pub const createRgbWithFormatFrom = createRGBSurfaceWithFormatFrom;
    pub const loadBmpRw = loadBMP_RW;
    pub const loadBmp = loadBMP;

    pub const free = freeSurface;

    // creation from existing
    pub const duplicate = duplicateSurface;
    pub const convertFormat = convertSurfaceFormat;

    // locking
    pub const mustLock = mustLockSurface;
    pub const lock = lockSurface;
    pub const unlock = unlockSurface;

    // export
    pub const saveBmpRw = saveBMP_RW;
    pub const saveBmp = saveBMP;

    // color key (transparency value)
    pub const setColorKey = setSurfaceColorKey;
    pub const hasColorKey = hasSurfaceColorKey;
    pub const getColorKey = getSurfaceColorKey;

    // blend mode during blitting
    pub const setBlendMode = setSurfaceBlendMode;
    pub const getBlendMode = getSurfaceBlendMode;

    // clip region during blitting
    pub const setClipRect = setSurfaceClipRect;
    pub const getClipRect = getSurfaceClipRect;

    // write
    pub const fillRect = surfaceFillRect;
    pub const fillRects = surfaceFillRects;
    pub const blit = blitSurface;
    pub const upperBlit = upperBlitSurface;
    pub const blitScaled = blitSurfaceScaled;
    pub const upperBlitScaled = upperBlitSurfaceScaled;
};

/// Allocate a new RGB surface.
pub fn createRGBSurface(
    width: c_int,
    height: c_int,
    depth: c_int,
    r_mask: u32,
    g_mask: u32,
    b_mask: u32,
    a_mask: u32,
) Error!*Surface {
    return SDL_CreateRGBSurface(
        0, // flags are unused and must be zero
        width,
        height,
        depth,
        r_mask,
        g_mask,
        b_mask,
        a_mask,
    ) orelse makeError();
}
extern fn SDL_CreateRGBSurface(
    flags: u32,
    width: c_int,
    height: c_int,
    depth: c_int,
    r_mask: u32,
    g_mask: u32,
    b_mask: u32,
    a_mask: u32,
) ?*Surface;

/// Allocate a new RGB surface with a specific pixel format.
pub fn createRGBSurfaceWithFormat(
    width: c_int,
    height: c_int,
    depth: c_int,
    format: PixelFormatEnum,
) Error!*Surface {
    return SDL_CreateRGBSurfaceWithFormat(
        0,
        width,
        height,
        depth,
        format,
    ) orelse makeError();
}
extern fn SDL_CreateRGBSurfaceWithFormat(
    flags: u32,
    width: c_int,
    height: c_int,
    depth: c_int,
    format: PixelFormatEnum,
) ?*Surface;

/// Allocate a new RGB surface with existing pixel data.
pub fn createRGBSurfaceFrom(
    pixels: *anyopaque,
    width: c_int,
    height: c_int,
    depth: c_int,
    pitch: c_int,
    r_mask: u32,
    g_mask: u32,
    b_mask: u32,
    a_mask: u32,
) Error!*Surface {
    return SDL_CreateRGBSurfaceFrom(
        pixels,
        width,
        height,
        depth,
        pitch,
        r_mask,
        g_mask,
        b_mask,
        a_mask,
    ) orelse makeError();
}
extern fn SDL_CreateRGBSurfaceFrom(
    pixels: *anyopaque,
    width: c_int,
    height: c_int,
    depth: c_int,
    pitch: c_int,
    r_mask: u32,
    g_mask: u32,
    b_mask: u32,
    a_mask: u32,
) ?*Surface;

/// Allocate a new RGB surface with with a specific pixel format and existing pixel data.
pub fn createRGBSurfaceWithFormatFrom(
    pixels: *anyopaque,
    width: c_int,
    height: c_int,
    depth: c_int,
    pitch: c_int,
    format: PixelFormatEnum,
) Error!*Surface {
    return SDL_CreateRGBSurfaceWithFormatFrom(
        pixels,
        width,
        height,
        depth,
        pitch,
        format,
    ) orelse makeError();
}
extern fn SDL_CreateRGBSurfaceWithFormatFrom(
    pixels: *anyopaque,
    width: c_int,
    height: c_int,
    depth: c_int,
    pitch: c_int,
    format: PixelFormatEnum,
) ?*Surface;

/// Free an RGB surface.
pub fn freeSurface(surface: *Surface) void {
    SDL_FreeSurface(surface);
}
extern fn SDL_FreeSurface(*Surface) void;

/// Evaluates to true if the surface needs to be locked before access.
pub fn mustLockSurface(surface: *const Surface) bool {
    // implementation of SDL_MUSTLOCK macro
    return surface.flags.rleaccel;
}

/// Set up a surface for directly accessing the pixels.
pub fn lockSurface(surface: *Surface) Error!void {
    if (SDL_LockSurface(surface) != 0) return makeError();
}
extern fn SDL_LockSurface(surface: *Surface) c_int;

/// Release a surface after directly accessing the pixels.
pub fn unlockSurface(surface: *Surface) void {
    SDL_UnlockSurface(surface);
}
extern fn SDL_UnlockSurface(surface: *Surface) void;

/// Load a BMP image from a seekable SDL data stream.
pub fn loadBMP_RW(src: *anyopaque, freesrc: c_int) Error!*Surface {
    return SDL_LoadBMP_RW(src, freesrc) orelse makeError();
}
extern fn SDL_LoadBMP_RW(src: *anyopaque, freesrc: c_int) ?*Surface;

/// Load a BMP image from a file.
pub fn loadBMP(file: [:0]const u8) Error!*Surface {
    // implementation of SDL_LoadBMP macro
    const rw_ops = try rwFromFile(file, "rb");
    // no need to defer cleanup of rw_ops, loadBMP_RW frees it
    return loadBMP_RW(rw_ops, 1);
}

/// Save a surface to a seekable SDL data stream in BMP format.
pub fn saveBMP_RW(surface: *Surface, dst: *anyopaque, freedst: c_int) Error!void {
    if (SDL_SaveBMP_RW(surface, dst, freedst) != 0) return makeError();
}
extern fn SDL_SaveBMP_RW(surface: *Surface, dst: *anyopaque, freedst: c_int) c_int;

/// Save a surface to a file.
pub fn saveBMP(surface: *Surface, file: [:0]const u8) Error!void {
    // implementation of SDL_SaveBMP macro
    const rw_ops = try rwFromFile(file, "wb");
    // no need to defer cleanup of rw_ops, saveBMP_RW frees it
    return saveBMP_RW(surface, rw_ops, 1);
}

/// Set the color key (transparent pixel) in a surface.
pub fn setSurfaceColorKey(
    surface: *Surface,
    flag: enum { enable, disable },
    key: u32,
) Error!void {
    const bool_flag = switch (flag) {
        .enable => True,
        .disable => False,
    };
    if (SDL_SetColorKey(surface, bool_flag, key) != 0) return makeError();
}
extern fn SDL_SetColorKey(surface: *Surface, flag: c_int, key: u32) c_int;

/// Returns whether the surface has a color key.
pub fn hasSurfaceColorKey(surface: *Surface) bool {
    return switch (SDL_HasColorKey(surface)) {
        True => true,
        False => false,
        else => unreachable,
    };
}
extern fn SDL_HasColorKey(surface: *Surface) Bool;

/// Get the color key (transparent pixel) for a surface.
pub fn getSurfaceColorKey(surface: *Surface, key: *u32) Error!void {
    if (SDL_GetColorKey(surface, key) != 0) return makeError();
}
extern fn SDL_GetColorKey(surface: *Surface, key: *u32) c_int;

/// Set the blend mode used for blit operations.
pub fn setSurfaceBlendMode(surface: *Surface, blend_mode: BlendMode) Error!void {
    if (SDL_SetSurfaceBlendMode(surface, blend_mode) != 0) return makeError();
}
extern fn SDL_SetSurfaceBlendMode(surface: *Surface, blend_mode: BlendMode) c_int;

/// Get the blend mode used for blit operations.
pub fn getSurfaceBlendMode(surface: *Surface, blend_mode: *BlendMode) Error!void {
    if (SDL_GetSurfaceBlendMode(surface, blend_mode) != 0) return makeError();
}
extern fn SDL_GetSurfaceBlendMode(surface: *Surface, blend_mode: *BlendMode) c_int;

/// Set the clipping rectangle for a surface.
/// Returns true if the rectangle intersects the surface,
/// otherwise false and blits will be completely clipped.
pub fn setSurfaceClipRect(surface: *Surface, rect: ?*const Rect) bool {
    return switch (SDL_SetClipRect(surface, rect)) {
        True => true,
        False => false,
        else => unreachable,
    };
}
extern fn SDL_SetClipRect(surface: *Surface, rect: ?*const Rect) Bool;

/// Get the clipping rectangle for a surface.
pub fn getSurfaceClipRect(surface: *Surface, rect: *Rect) void {
    SDL_GetClipRect(surface, rect);
}
extern fn SDL_GetClipRect(surface: *Surface, rect: *Rect) void;

/// Creates a new surface identical to the existing surface.
pub fn duplicateSurface(surface: *Surface) Error!*Surface {
    return SDL_DuplicateSurface(surface) orelse makeError();
}
extern fn SDL_DuplicateSurface(surface: *Surface) ?*Surface;

/// Copy an existing surface to a new surface of the specified format enum.
pub fn convertSurfaceFormat(
    src_surface: *Surface,
    pixel_format: PixelFormatEnum,
) Error!*Surface {
    return SDL_ConvertSurfaceFormat(
        src_surface,
        pixel_format,
        0, // flags are leftover from SDL 1.2's API and should be zero
    ) orelse makeError();
}
extern fn SDL_ConvertSurfaceFormat(
    src_surface: *Surface,
    pixel_format: PixelFormatEnum,
    flags: u32,
) ?*Surface;

/// Perform a fast fill of a rectangle with a specific color.
pub fn surfaceFillRect(
    dst_surface: *Surface,
    rect: ?*const Rect,
    color: u32,
) Error!void {
    if (SDL_FillRect(dst_surface, rect, color) != 0) return makeError();
}
extern fn SDL_FillRect(
    dst_surface: *Surface,
    rect: ?*const Rect,
    color: u32,
) c_int;

/// Perform a fast fill of a set of rectangles with a specific color.
pub fn surfaceFillRects(
    dst_surface: *Surface,
    rects: []const Rect,
    color: u32,
) Error!void {
    if (SDL_FillRects(
        dst_surface,
        rects.ptr,
        @intCast(rects.len),
        color,
    ) != 0) return makeError();
}
extern fn SDL_FillRects(
    dst_surface: *Surface,
    rects: [*c]const Rect,
    count: c_int,
    color: u32,
) c_int;

pub const blitSurface = upperBlitSurface;
const SDL_BlitSurface = SDL_UpperBlit;

/// Perform a fast blit from the source surface to the destination surface.
pub fn upperBlitSurface(
    src_surface: *Surface,
    src_rect: ?*const Rect,
    dst_surface: *Surface,
    dst_rect: ?*const Rect,
) Error!void {
    if (SDL_UpperBlit(
        src_surface,
        src_rect,
        dst_surface,
        dst_rect,
    ) != 0) return makeError();
}
extern fn SDL_UpperBlit(
    src_surface: *Surface,
    src_rect: ?*const Rect,
    dst_surface: *Surface,
    dst_rect: ?*const Rect,
) c_int;

pub const blitSurfaceScaled = upperBlitSurfaceScaled;
const SDL_BlitScaled = SDL_UpperBlitScaled;

/// Perform a scaled surface copy to a destination surface.
pub fn upperBlitSurfaceScaled(
    src_surface: *Surface,
    src_rect: ?*const Rect,
    dst_surface: *Surface,
    dst_rect: ?*const Rect,
) Error!void {
    if (SDL_UpperBlitScaled(
        src_surface,
        src_rect,
        dst_surface,
        dst_rect,
    ) != 0) return makeError();
}
extern fn SDL_UpperBlitScaled(
    src_surface: *Surface,
    src_rect: ?*const Rect,
    dst_surface: *Surface,
    dst_rect: ?*const Rect,
) c_int;

//--------------------------------------------------------------------------------------------------
//
// Platform-specific Window Management (SDL_syswm.h)
//
//--------------------------------------------------------------------------------------------------
pub const SysWMType = enum(c_int) {
    unknown,
    windows,
    x11,
    directfb,
    cocoa,
    uikit,
    wayland,
    mir, // no longer available, left for api/abi compatibility. remove in 2.1!
    winrt,
    android,
    vivante,
    os2,
    haiku,
    kmsdrm,
    riscos,
};

pub const SysWMInfo = extern struct {
    version: Version,
    subsystem: SysWMType,
    info: extern union {
        win: extern struct {
            hwnd: *opaque {},
            hdc: *opaque {},
            hinstance: *opaque {},
        },
        x11: extern struct {
            display: *opaque {},
            window: *opaque {},
        },
        winrt: extern struct {
            window: *opaque {},
        },
        dfb: extern struct {
            dfb: *opaque {},
            window: *opaque {},
            surface: *opaque {},
        },
        cocoa: extern struct {
            window: *opaque {},
        },
        uikit: extern struct {
            window: *opaque {},
            framebuffer: c_uint,
            colorbuffer: c_uint,
            resolveFramebuffer: c_uint,
        },
        wl: extern struct {
            display: *opaque {},
            surface: *opaque {},
            shell_surface: *opaque {},
        },
        android: extern struct {
            window: *opaque {},
            surface: *opaque {},
        },
        vivante: extern struct {
            display: *opaque {},
            window: *opaque {},
        },
        dummy: [64]u8,
        // MIR -- SDL unsupported and recommended to drop after 2.1

        comptime {
            assert(@sizeOf(@This()) == 64);
        }
    },
};

/// Get driver-specific information about a window.
///
/// The caller must initialize the `info` structure's version by using
/// `VERSION`, and then this function will fill in the rest
/// of the structure with information about the given window.
///
/// returns true if the function is implemented and the `version` member
/// of the `info` struct is valid, or false if the information
/// could not be retrieved
pub fn getWindowWMInfo(window: *Window, info: *SysWMInfo) bool {
    return SDL_GetWindowWMInfo(window, info) == True;
}
extern fn SDL_GetWindowWMInfo(window: *Window, info: *SysWMInfo) Bool;

//--------------------------------------------------------------------------------------------------
//
// Clipboard Handling (SDL_clipboard.h)
//
//--------------------------------------------------------------------------------------------------
// TODO

//--------------------------------------------------------------------------------------------------
//
// Vulkan Support (SDL_vulkan.h)
//
//--------------------------------------------------------------------------------------------------
// TODO

//--------------------------------------------------------------------------------------------------
//
// Metal Support (SDL_metal.h)
//
//--------------------------------------------------------------------------------------------------
// TODO

//--------------------------------------------------------------------------------------------------
//
// Event Handling (SDL_events.h)
//
//--------------------------------------------------------------------------------------------------
pub const EventType = enum(u32) {
    firstevent = 0,

    quit = 0x100,
    app_terminating,
    app_lowmemory,
    app_willenterbackground,
    app_didenterbackground,
    app_willenterforeground,
    app_didenterforeground,
    localechanged,

    displayevent = 0x150,

    windowevent = 0x200,
    syswmevent,

    keydown = 0x300,
    keyup,
    textediting,
    textinput,
    keymapchanged,
    textediting_ext,
    mousemotion = 0x400,
    mousebuttondown,
    mousebuttonup,
    mousewheel,

    joyaxismotion = 0x600,
    joyballmotion,
    joyhatmotion,
    joybuttondown,
    joybuttonup,
    joydeviceadded,
    joydeviceremoved,
    joybatteryupdated,

    controlleraxismotion = 0x650,
    controllerbuttondown,
    controllerbuttonup,
    controllerdeviceadded,
    controllerdeviceremoved,
    controllerdeviceremapped,
    controllertouchpaddown,
    controllertouchpadmotion,
    controllertouchpadup,
    controllersensorupdate,

    fingerdown = 0x700,
    fingerup,
    fingermotion,

    dollargesture = 0x800,
    dollarrecord,
    multigesture,

    clipboardupdate = 0x900,

    dropfile = 0x1000,
    droptext,
    dropbegin,
    dropcomplete,

    audiodeviceadded = 0x1100,
    audiodeviceremoved,

    sensorupdate = 0x1200,

    render_targets_reset = 0x2000,
    render_device_reset,

    pollsentinel = 0x7f00,

    userevent = 0x8000,

    lastevent = 0xffff,

    _,
};

pub const DisplayEventId = enum(u8) {
    none,
    orientation,
    connected,
    disconnected,
};

pub const WindowEventId = enum(u8) {
    none,
    shown,
    hidden,
    exposed,

    moved,

    resized,
    size_changed,

    minimized,
    maximized,
    restored,

    enter,
    leave,
    focus_gained,
    focus_lost,
    close,
    take_focus,
    hit_test,
    iccprof_changed,
    display_changed,
};

pub const ReleasedOrPressed = enum(u8) {
    released,
    pressed,
};

pub const CommonEvent = extern struct {
    type: EventType,
    timestamp: u32,
};

pub const DisplayEvent = extern struct {
    type: EventType,
    timestamp: u32,
    display: DisplayID,
    event: DisplayEventId,
    padding1: u8,
    padding2: u8,
    padding3: u8,
    data1: i32,
};

pub const WindowEvent = extern struct {
    type: EventType,
    timestamp: u32,
    window_id: WindowID,
    event: WindowEventId,
    padding1: u8,
    padding2: u8,
    padding3: u8,
    data1: c_int,
    data2: c_int,
};

pub const KeyboardEvent = extern struct {
    type: EventType,
    timestamp: u32,
    window_id: WindowID,
    state: ReleasedOrPressed,
    repeat: u8,
    padding2: u8,
    padding3: u8,
    keysym: Keysym,
};

pub const TextEditingEvent = extern struct {
    type: EventType,
    timestamp: u32,
    window_id: WindowID,
    text: [text_size]u8,
    start: c_int,
    length: c_int,

    const text_size = 32;
};

pub const TextEditingExtEvent = extern struct {
    type: EventType,
    timestamp: u32,
    window_id: WindowID,
    text: [*:0]u8,
    start: c_int,
    length: c_int,
};

pub const TextInputEvent = extern struct {
    type: EventType,
    timestamp: u32,
    window_id: WindowID,
    text: [text_size]u8,

    const text_size = 32;
};

pub const MouseMotionEvent = extern struct {
    type: EventType,
    timestamp: u32,
    window_id: WindowID,
    which: MouseID,
    state: u32,
    x: c_int,
    y: c_int,
    xrel: c_int,
    yrel: c_int,
};

pub const MouseButtonEvent = extern struct {
    type: EventType,
    timestamp: u32,
    window_id: WindowID,
    which: MouseID,
    button: u8,
    state: ReleasedOrPressed,
    clicks: u8,
    padding1: u8,
    x: c_int,
    y: c_int,
};

pub const MouseWheelEvent = extern struct {
    type: EventType,
    timestamp: u32,
    window_id: WindowID,
    which: MouseID,
    x: c_int,
    y: c_int,
    direction: MouseWheelDirection,
    preciseX: f32,
    preciseY: f32,
};

pub const TouchFingerEvent = extern struct {
    type: EventType,
    timestamp: u32,
    touch_id: TouchId,
    finger_id: FingerId,
    x: f32,
    y: f32,
    dx: f32,
    dy: f32,
    pressure: f32,
    window_id: WindowID,
};

pub const QuitEvent = extern struct {
    type: EventType,
    timestamp: u32,
};

pub const DropEvent = extern struct {
    type: EventType,
    timestamp: u32,
    file: ?[*:0]u8,
    window_id: WindowID,
};

pub const ControllerDeviceEvent = extern struct {
    type: EventType,
    timestamp: u32,
    which: JoystickID,
};

pub const Event = extern union {
    type: EventType,
    common: CommonEvent,
    display: DisplayEvent,
    window: WindowEvent,
    key: KeyboardEvent,
    edit: TextEditingEvent,
    editExt: TextEditingExtEvent,
    text: TextInputEvent,
    motion: MouseMotionEvent,
    button: MouseButtonEvent,
    wheel: MouseWheelEvent,
    controllerdevice: ControllerDeviceEvent,
    touch: TouchFingerEvent,
    quit: QuitEvent,
    drop: DropEvent,

    padding: [size]u8,

    const size = if (@sizeOf(usize) <= 8) 56 else if (@sizeOf(usize) == 16) 64 else 3 * @sizeOf(usize);

    comptime {
        assert(@sizeOf(Event) == size);
    }
};

pub fn pollEvent(event: ?*Event) bool {
    return SDL_PollEvent(event) > 0;
}
extern fn SDL_PollEvent(event: ?*Event) c_int;

/// Returns true if event was added, false if event was filtered out
pub fn pushEvent(event: *Event) Error!bool {
    const status = SDL_PushEvent(event);
    if (status < 0) return makeError();
    return status == 1;
}
extern fn SDL_PushEvent(event: *Event) c_int;

//--------------------------------------------------------------------------------------------------
//
// Keyboard Support (SDL_keyboard.h, SDL_keycode.h, SDL_scancode.h)
//
//--------------------------------------------------------------------------------------------------
pub const Scancode = enum(u32) {
    unknown = 0,
    a = 4,
    b = 5,
    c = 6,
    d = 7,
    e = 8,
    f = 9,
    g = 10,
    h = 11,
    i = 12,
    j = 13,
    k = 14,
    l = 15,
    m = 16,
    n = 17,
    o = 18,
    p = 19,
    q = 20,
    r = 21,
    s = 22,
    t = 23,
    u = 24,
    v = 25,
    w = 26,
    x = 27,
    y = 28,
    z = 29,
    @"1" = 30,
    @"2" = 31,
    @"3" = 32,
    @"4" = 33,
    @"5" = 34,
    @"6" = 35,
    @"7" = 36,
    @"8" = 37,
    @"9" = 38,
    @"0" = 39,
    @"return" = 40,
    escape = 41,
    backspace = 42,
    tab = 43,
    space = 44,
    minus = 45,
    equals = 46,
    leftbracket = 47,
    rightbracket = 48,
    backslash = 49,
    nonushash = 50,
    semicolon = 51,
    apostrophe = 52,
    grave = 53,
    comma = 54,
    period = 55,
    slash = 56,
    capslock = 57,
    f1 = 58,
    f2 = 59,
    f3 = 60,
    f4 = 61,
    f5 = 62,
    f6 = 63,
    f7 = 64,
    f8 = 65,
    f9 = 66,
    f10 = 67,
    f11 = 68,
    f12 = 69,
    printscreen = 70,
    scrolllock = 71,
    pause = 72,
    insert = 73,
    home = 74,
    pageup = 75,
    delete = 76,
    end = 77,
    pagedown = 78,
    right = 79,
    left = 80,
    down = 81,
    up = 82,
    numlockclear = 83,
    kp_divide = 84,
    kp_multiply = 85,
    kp_minus = 86,
    kp_plus = 87,
    kp_enter = 88,
    kp_1 = 89,
    kp_2 = 90,
    kp_3 = 91,
    kp_4 = 92,
    kp_5 = 93,
    kp_6 = 94,
    kp_7 = 95,
    kp_8 = 96,
    kp_9 = 97,
    kp_0 = 98,
    kp_period = 99,
    nonusbackslash = 100,
    application = 101,
    power = 102,
    kp_equals = 103,
    f13 = 104,
    f14 = 105,
    f15 = 106,
    f16 = 107,
    f17 = 108,
    f18 = 109,
    f19 = 110,
    f20 = 111,
    f21 = 112,
    f22 = 113,
    f23 = 114,
    f24 = 115,
    execute = 116,
    help = 117,
    menu = 118,
    select = 119,
    stop = 120,
    again = 121,
    undo = 122,
    cut = 123,
    copy = 124,
    paste = 125,
    find = 126,
    mute = 127,
    volumeup = 128,
    volumedown = 129,
    kp_comma = 133,
    kp_equalsas400 = 134,
    international1 = 135,
    international2 = 136,
    international3 = 137,
    international4 = 138,
    international5 = 139,
    international6 = 140,
    international7 = 141,
    international8 = 142,
    international9 = 143,
    lang1 = 144,
    lang2 = 145,
    lang3 = 146,
    lang4 = 147,
    lang5 = 148,
    lang6 = 149,
    lang7 = 150,
    lang8 = 151,
    lang9 = 152,
    alterase = 153,
    sysreq = 154,
    cancel = 155,
    clear = 156,
    prior = 157,
    return2 = 158,
    separator = 159,
    out = 160,
    oper = 161,
    clearagain = 162,
    crsel = 163,
    exsel = 164,
    kp_00 = 176,
    kp_000 = 177,
    thousandsseparator = 178,
    decimalseparator = 179,
    currencyunit = 180,
    currencysubunit = 181,
    kp_leftparen = 182,
    kp_rightparen = 183,
    kp_leftbrace = 184,
    kp_rightbrace = 185,
    kp_tab = 186,
    kp_backspace = 187,
    kp_a = 188,
    kp_b = 189,
    kp_c = 190,
    kp_d = 191,
    kp_e = 192,
    kp_f = 193,
    kp_xor = 194,
    kp_power = 195,
    kp_percent = 196,
    kp_less = 197,
    kp_greater = 198,
    kp_ampersand = 199,
    kp_dblampersand = 200,
    kp_verticalbar = 201,
    kp_dblverticalbar = 202,
    kp_colon = 203,
    kp_hash = 204,
    kp_space = 205,
    kp_at = 206,
    kp_exclam = 207,
    kp_memstore = 208,
    kp_memrecall = 209,
    kp_memclear = 210,
    kp_memadd = 211,
    kp_memsubtract = 212,
    kp_memmultiply = 213,
    kp_memdivide = 214,
    kp_plusminus = 215,
    kp_clear = 216,
    kp_clearentry = 217,
    kp_binary = 218,
    kp_octal = 219,
    kp_decimal = 220,
    kp_hexadecimal = 221,
    lctrl = 224,
    lshift = 225,
    lalt = 226,
    lgui = 227,
    rctrl = 228,
    rshift = 229,
    ralt = 230,
    rgui = 231,
    mode = 257,
    audionext = 258,
    audioprev = 259,
    audiostop = 260,
    audioplay = 261,
    audiomute = 262,
    mediaselect = 263,
    www = 264,
    mail = 265,
    calculator = 266,
    computer = 267,
    ac_search = 268,
    ac_home = 269,
    ac_back = 270,
    ac_forward = 271,
    ac_stop = 272,
    ac_refresh = 273,
    ac_bookmarks = 274,
    brightnessdown = 275,
    brightnessup = 276,
    displayswitch = 277,
    kbdillumtoggle = 278,
    kbdillumdown = 279,
    kbdillumup = 280,
    eject = 281,
    sleep = 282,
    app1 = 283,
    app2 = 284,
    audiorewind = 285,
    audiofastforward = 286,
    softleft = 287,
    softright = 288,
    call = 289,
    endcall = 290,
    _,
};

pub const Keycode = enum(c_int) {
    unknown = 0,
    @"return" = '\r',
    escape = '\x1b',
    backspace = '\x08',
    tab = '\t',
    space = ' ',
    exclaim = '!',
    quotedbl = '"',
    hash = '#',
    percent = '%',
    dollar = '$',
    ampersand = '&',
    quote = '\'',
    leftparen = '(',
    rightparen = ')',
    asterisk = '*',
    plus = '+',
    comma = ',',
    minus = '-',
    period = '.',
    slash = '/',
    @"0" = '0',
    @"1" = '1',
    @"2" = '2',
    @"3" = '3',
    @"4" = '4',
    @"5" = '5',
    @"6" = '6',
    @"7" = '7',
    @"8" = '8',
    @"9" = '9',
    colon = ':',
    semicolon = ';',
    less = '<',
    equals = '=',
    greater = '>',
    question = '?',
    at = '@',
    leftbracket = '[',
    backslash = '\\',
    rightbracket = ']',
    caret = '^',
    underscore = '_',
    backquote = '`',
    a = 'a',
    b = 'b',
    c = 'c',
    d = 'd',
    e = 'e',
    f = 'f',
    g = 'g',
    h = 'h',
    i = 'i',
    j = 'j',
    k = 'k',
    l = 'l',
    m = 'm',
    n = 'n',
    o = 'o',
    p = 'p',
    q = 'q',
    r = 'r',
    s = 's',
    t = 't',
    u = 'u',
    v = 'v',
    w = 'w',
    x = 'x',
    y = 'y',
    z = 'z',
    capslock = @backingInt(Scancode.capslock) | mask,
    f1 = @backingInt(Scancode.f1) | mask,
    f2 = @backingInt(Scancode.f2) | mask,
    f3 = @backingInt(Scancode.f3) | mask,
    f4 = @backingInt(Scancode.f4) | mask,
    f5 = @backingInt(Scancode.f5) | mask,
    f6 = @backingInt(Scancode.f6) | mask,
    f7 = @backingInt(Scancode.f7) | mask,
    f8 = @backingInt(Scancode.f8) | mask,
    f9 = @backingInt(Scancode.f9) | mask,
    f10 = @backingInt(Scancode.f10) | mask,
    f11 = @backingInt(Scancode.f11) | mask,
    f12 = @backingInt(Scancode.f12) | mask,
    printscreen = @backingInt(Scancode.printscreen) | mask,
    scrolllock = @backingInt(Scancode.scrolllock) | mask,
    pause = @backingInt(Scancode.pause) | mask,
    insert = @backingInt(Scancode.insert) | mask,
    home = @backingInt(Scancode.home) | mask,
    pageup = @backingInt(Scancode.pageup) | mask,
    delete = '\x7f',
    end = @backingInt(Scancode.end) | mask,
    pagedown = @backingInt(Scancode.pagedown) | mask,
    right = @backingInt(Scancode.right) | mask,
    left = @backingInt(Scancode.left) | mask,
    down = @backingInt(Scancode.down) | mask,
    up = @backingInt(Scancode.up) | mask,
    numlockclear = @backingInt(Scancode.numlockclear) | mask,
    kp_divide = @backingInt(Scancode.kp_divide) | mask,
    kp_multiply = @backingInt(Scancode.kp_multiply) | mask,
    kp_minus = @backingInt(Scancode.kp_minus) | mask,
    kp_plus = @backingInt(Scancode.kp_plus) | mask,
    kp_enter = @backingInt(Scancode.kp_enter) | mask,
    kp_1 = @backingInt(Scancode.kp_1) | mask,
    kp_2 = @backingInt(Scancode.kp_2) | mask,
    kp_3 = @backingInt(Scancode.kp_3) | mask,
    kp_4 = @backingInt(Scancode.kp_4) | mask,
    kp_5 = @backingInt(Scancode.kp_5) | mask,
    kp_6 = @backingInt(Scancode.kp_6) | mask,
    kp_7 = @backingInt(Scancode.kp_7) | mask,
    kp_8 = @backingInt(Scancode.kp_8) | mask,
    kp_9 = @backingInt(Scancode.kp_9) | mask,
    kp_0 = @backingInt(Scancode.kp_0) | mask,
    kp_period = @backingInt(Scancode.kp_period) | mask,
    application = @backingInt(Scancode.application) | mask,
    power = @backingInt(Scancode.power) | mask,
    kp_equals = @backingInt(Scancode.kp_equals) | mask,
    f13 = @backingInt(Scancode.f13) | mask,
    f14 = @backingInt(Scancode.f14) | mask,
    f15 = @backingInt(Scancode.f15) | mask,
    f16 = @backingInt(Scancode.f16) | mask,
    f17 = @backingInt(Scancode.f17) | mask,
    f18 = @backingInt(Scancode.f18) | mask,
    f19 = @backingInt(Scancode.f19) | mask,
    f20 = @backingInt(Scancode.f20) | mask,
    f21 = @backingInt(Scancode.f21) | mask,
    f22 = @backingInt(Scancode.f22) | mask,
    f23 = @backingInt(Scancode.f23) | mask,
    f24 = @backingInt(Scancode.f24) | mask,
    execute = @backingInt(Scancode.execute) | mask,
    help = @backingInt(Scancode.help) | mask,
    menu = @backingInt(Scancode.menu) | mask,
    select = @backingInt(Scancode.select) | mask,
    stop = @backingInt(Scancode.stop) | mask,
    again = @backingInt(Scancode.again) | mask,
    undo = @backingInt(Scancode.undo) | mask,
    cut = @backingInt(Scancode.cut) | mask,
    copy = @backingInt(Scancode.copy) | mask,
    paste = @backingInt(Scancode.paste) | mask,
    find = @backingInt(Scancode.find) | mask,
    mute = @backingInt(Scancode.mute) | mask,
    volumeup = @backingInt(Scancode.volumeup) | mask,
    volumedown = @backingInt(Scancode.volumedown) | mask,
    kp_comma = @backingInt(Scancode.kp_comma) | mask,
    kp_equalsas400 = @backingInt(Scancode.kp_equalsas400) | mask,
    alterase = @backingInt(Scancode.alterase) | mask,
    sysreq = @backingInt(Scancode.sysreq) | mask,
    cancel = @backingInt(Scancode.cancel) | mask,
    clear = @backingInt(Scancode.clear) | mask,
    prior = @backingInt(Scancode.prior) | mask,
    return2 = @backingInt(Scancode.return2) | mask,
    separator = @backingInt(Scancode.separator) | mask,
    out = @backingInt(Scancode.out) | mask,
    oper = @backingInt(Scancode.oper) | mask,
    clearagain = @backingInt(Scancode.clearagain) | mask,
    crsel = @backingInt(Scancode.crsel) | mask,
    exsel = @backingInt(Scancode.exsel) | mask,
    kp_00 = @backingInt(Scancode.kp_00) | mask,
    kp_000 = @backingInt(Scancode.kp_000) | mask,
    thousandsseparator = @backingInt(Scancode.thousandsseparator) | mask,
    decimalseparator = @backingInt(Scancode.decimalseparator) | mask,
    currencyunit = @backingInt(Scancode.currencyunit) | mask,
    currencysubunit = @backingInt(Scancode.currencysubunit) | mask,
    kp_leftparen = @backingInt(Scancode.kp_leftparen) | mask,
    kp_rightparen = @backingInt(Scancode.kp_rightparen) | mask,
    kp_leftbrace = @backingInt(Scancode.kp_leftbrace) | mask,
    kp_rightbrace = @backingInt(Scancode.kp_rightbrace) | mask,
    kp_tab = @backingInt(Scancode.kp_tab) | mask,
    kp_backspace = @backingInt(Scancode.kp_backspace) | mask,
    kp_a = @backingInt(Scancode.kp_a) | mask,
    kp_b = @backingInt(Scancode.kp_b) | mask,
    kp_c = @backingInt(Scancode.kp_c) | mask,
    kp_d = @backingInt(Scancode.kp_d) | mask,
    kp_e = @backingInt(Scancode.kp_e) | mask,
    kp_f = @backingInt(Scancode.kp_f) | mask,
    kp_xor = @backingInt(Scancode.kp_xor) | mask,
    kp_power = @backingInt(Scancode.kp_power) | mask,
    kp_percent = @backingInt(Scancode.kp_percent) | mask,
    kp_less = @backingInt(Scancode.kp_less) | mask,
    kp_greater = @backingInt(Scancode.kp_greater) | mask,
    kp_ampersand = @backingInt(Scancode.kp_ampersand) | mask,
    kp_dblampersand = @backingInt(Scancode.kp_dblampersand) | mask,
    kp_verticalbar = @backingInt(Scancode.kp_verticalbar) | mask,
    kp_dblverticalbar = @backingInt(Scancode.kp_dblverticalbar) | mask,
    kp_colon = @backingInt(Scancode.kp_colon) | mask,
    kp_hash = @backingInt(Scancode.kp_hash) | mask,
    kp_space = @backingInt(Scancode.kp_space) | mask,
    kp_at = @backingInt(Scancode.kp_at) | mask,
    kp_exclam = @backingInt(Scancode.kp_exclam) | mask,
    kp_memstore = @backingInt(Scancode.kp_memstore) | mask,
    kp_memrecall = @backingInt(Scancode.kp_memrecall) | mask,
    kp_memclear = @backingInt(Scancode.kp_memclear) | mask,
    kp_memadd = @backingInt(Scancode.kp_memadd) | mask,
    kp_memsubtract = @backingInt(Scancode.kp_memsubtract) | mask,
    kp_memmultiply = @backingInt(Scancode.kp_memmultiply) | mask,
    kp_memdivide = @backingInt(Scancode.kp_memdivide) | mask,
    kp_plusminus = @backingInt(Scancode.kp_plusminus) | mask,
    kp_clear = @backingInt(Scancode.kp_clear) | mask,
    kp_clearentry = @backingInt(Scancode.kp_clearentry) | mask,
    kp_binary = @backingInt(Scancode.kp_binary) | mask,
    kp_octal = @backingInt(Scancode.kp_octal) | mask,
    kp_decimal = @backingInt(Scancode.kp_decimal) | mask,
    kp_hexadecimal = @backingInt(Scancode.kp_hexadecimal) | mask,
    lctrl = @backingInt(Scancode.lctrl) | mask,
    lshift = @backingInt(Scancode.lshift) | mask,
    lalt = @backingInt(Scancode.lalt) | mask,
    lgui = @backingInt(Scancode.lgui) | mask,
    rctrl = @backingInt(Scancode.rctrl) | mask,
    rshift = @backingInt(Scancode.rshift) | mask,
    ralt = @backingInt(Scancode.ralt) | mask,
    rgui = @backingInt(Scancode.rgui) | mask,
    mode = @backingInt(Scancode.mode) | mask,
    audionext = @backingInt(Scancode.audionext) | mask,
    audioprev = @backingInt(Scancode.audioprev) | mask,
    audiostop = @backingInt(Scancode.audiostop) | mask,
    audioplay = @backingInt(Scancode.audioplay) | mask,
    audiomute = @backingInt(Scancode.audiomute) | mask,
    mediaselect = @backingInt(Scancode.mediaselect) | mask,
    www = @backingInt(Scancode.www) | mask,
    mail = @backingInt(Scancode.mail) | mask,
    calculator = @backingInt(Scancode.calculator) | mask,
    computer = @backingInt(Scancode.computer) | mask,
    ac_search = @backingInt(Scancode.ac_search) | mask,
    ac_home = @backingInt(Scancode.ac_home) | mask,
    ac_back = @backingInt(Scancode.ac_back) | mask,
    ac_forward = @backingInt(Scancode.ac_forward) | mask,
    ac_stop = @backingInt(Scancode.ac_stop) | mask,
    ac_refresh = @backingInt(Scancode.ac_refresh) | mask,
    ac_bookmarks = @backingInt(Scancode.ac_bookmarks) | mask,
    brightnessdown = @backingInt(Scancode.brightnessdown) | mask,
    brightnessup = @backingInt(Scancode.brightnessup) | mask,
    displayswitch = @backingInt(Scancode.displayswitch) | mask,
    kbdillumtoggle = @backingInt(Scancode.kbdillumtoggle) | mask,
    kbdillumdown = @backingInt(Scancode.kbdillumdown) | mask,
    kbdillumup = @backingInt(Scancode.kbdillumup) | mask,
    eject = @backingInt(Scancode.eject) | mask,
    sleep = @backingInt(Scancode.sleep) | mask,
    app1 = @backingInt(Scancode.app1) | mask,
    app2 = @backingInt(Scancode.app2) | mask,
    audiorewind = @backingInt(Scancode.audiorewind) | mask,
    audiofastforward = @backingInt(Scancode.audiofastforward) | mask,
    softleft = @backingInt(Scancode.softleft) | mask,
    softright = @backingInt(Scancode.softright) | mask,
    call = @backingInt(Scancode.call) | mask,
    endcall = @backingInt(Scancode.endcall) | mask,
    _,

    const mask = 1 << 30;
};

pub const Keysym = extern struct {
    scancode: Scancode,
    sym: Keycode,
    mod: u16,
    unused: u32,
};

pub fn getKeyboardState() []const u8 {
    var numkeys: c_int = 0;
    if (SDL_GetKeyboardState(&numkeys)) |ptr| {
        return ptr[0..@as(usize, @intCast(numkeys))];
    } else {
        return &.{};
    }
}
extern fn SDL_GetKeyboardState(numkeys: ?*c_int) ?[*]const u8;

//--------------------------------------------------------------------------------------------------
//
// Mouse Support (SDL_mouse.h)
//
//--------------------------------------------------------------------------------------------------
pub const MouseID = u32;

pub const MouseWheelDirection = enum(c_int) {
    normal,
    flipped,
};

pub const getMouseFocus = SDL_GetMouseFocus;
extern fn SDL_GetMouseFocus() ?*Window;

pub const getMouseState = SDL_GetMouseState;
extern fn SDL_GetMouseState(x: ?*c_int, y: ?*c_int) u32;

const ShowCursorToggleOption = enum(c_int) { enable, disable, query };
pub fn showCursor(toggle: ShowCursorToggleOption) Error!void {
    if (SDL_ShowCursor(toggle) < 0) return makeError();
}
extern fn SDL_ShowCursor(toggle: ShowCursorToggleOption) c_int;

//--------------------------------------------------------------------------------------------------
//
// Touch (SDL_touch.h)
//
//--------------------------------------------------------------------------------------------------

pub const TouchId = i64;
pub const FingerId = i64;

// TODO: Add touch functions

//--------------------------------------------------------------------------------------------------
//
// Joystick Support (SDL_joystick.h)
//
//--------------------------------------------------------------------------------------------------
pub const JoystickID = i32;

pub const JOYSTICK_AXIS_MAX = 32767;
pub const JOYSTICK_AXIS_MIN = -32768;

// TODO: Add joystick functions

//--------------------------------------------------------------------------------------------------
//
// Game Controller Support (SDL_gamecontroller.h)
//
//--------------------------------------------------------------------------------------------------
pub const GameController = opaque {
    pub const Axis = enum(c_int) {
        leftx,
        lefty,
        rightx,
        righty,
        triggerleft,
        triggerright,
    };
    pub const Button = enum(c_int) {
        a,
        b,
        x,
        y,
        back,
        guide,
        start,
        leftstick,
        rightstick,
        leftshoulder,
        rightshoulder,
        dpad_up,
        dpad_down,
        dpad_left,
        dpad_right,
        misc1,
        paddle1,
        paddle2,
        paddle3,
        paddle4,
        touchpad,
    };
    pub const open = gameControllerOpen;
    pub const close = gameControllerClose;
    pub const getAxis = gameControllerGetAxis;
    pub const getButton = gameControllerGetButton;
};

/// Open a game controller for use.
pub fn gameControllerOpen(joystick_index: c_int) Error!*GameController {
    if (SDL_GameControllerOpen(joystick_index)) |controller| {
        return controller;
    } else {
        return makeError();
    }
}
extern fn SDL_GameControllerOpen(joystick_index: c_int) ?*GameController;

/// Close a game controller previously opened with SDL_GameControllerOpen().
pub fn gameControllerClose(controller: *GameController) void {
    SDL_GameControllerClose(controller);
}
extern fn SDL_GameControllerClose(joystick: *GameController) void;

/// Get the current state of an axis control on a game controller.
pub fn gameControllerGetAxis(controller: *GameController, axis: GameController.Axis) i16 {
    return SDL_GameControllerGetAxis(controller, @backingInt(axis));
}
extern fn SDL_GameControllerGetAxis(*GameController, axis: c_int) i16;

/// Get the current state of a button on a game controller.
pub fn gameControllerGetButton(controller: *GameController, button: GameController.Button) bool {
    return (SDL_GameControllerGetButton(controller, @backingInt(button)) != 0);
}
extern fn SDL_GameControllerGetButton(controller: *GameController, button: c_int) u8;

//--------------------------------------------------------------------------------------------------
//
// Sensors (SDL_sensor.h)
//
//--------------------------------------------------------------------------------------------------
// TODO

//--------------------------------------------------------------------------------------------------
//
// Force Feedback Support (SDL_haptic.h)
//
//--------------------------------------------------------------------------------------------------
// TODO

//--------------------------------------------------------------------------------------------------
//
// Audio Device Management, Playing and Recording (SDL_audio.h)
//
//--------------------------------------------------------------------------------------------------
pub const AUDIO_MASK_BITSIZE = @as(c_int, 0xFF);
pub const AUDIO_MASK_DATATYPE = @as(c_int, 1) << @as(c_int, 8);
pub const AUDIO_MASK_ENDIAN = @as(c_int, 1) << @as(c_int, 12);
pub const AUDIO_MASK_SIGNED = @as(c_int, 1) << @as(c_int, 15);
pub inline fn AUDIO_BITSIZE(x: c_int) c_int {
    return x & AUDIO_MASK_BITSIZE;
}
pub inline fn AUDIO_ISFLOAT(x: c_int) bool {
    return (x & AUDIO_MASK_DATATYPE) != 0;
}
pub inline fn AUDIO_ISBIGENDIAN(x: c_int) bool {
    return (x & AUDIO_MASK_ENDIAN) != 0;
}
pub inline fn AUDIO_ISSIGNED(x: c_int) bool {
    return (x & AUDIO_MASK_SIGNED) != 0;
}
pub inline fn AUDIO_ISINT(x: c_int) bool {
    return !AUDIO_ISFLOAT(x);
}
pub inline fn AUDIO_ISLITTLEENDIAN(x: c_int) bool {
    return !AUDIO_ISBIGENDIAN(x);
}
pub inline fn AUDIO_ISUNSIGNED(x: c_int) bool {
    return !AUDIO_ISSIGNED(x);
}
pub const AUDIO_U8 = 0x0008;
pub const AUDIO_S8 = 0x8008;
pub const AUDIO_U16LSB = 0x0010;
pub const AUDIO_S16LSB = 0x8010;
pub const AUDIO_U16MSB = 0x1010;
pub const AUDIO_S16MSB = 0x9010;
pub const AUDIO_U16 = AUDIO_U16LSB;
pub const AUDIO_S16 = AUDIO_S16LSB;
pub const AUDIO_S32LSB = 0x8020;
pub const AUDIO_S32MSB = 0x9020;
pub const AUDIO_S32 = AUDIO_S32LSB;
pub const AUDIO_F32LSB = 0x8120;
pub const AUDIO_F32MSB = 0x9120;
pub const AUDIO_F32 = AUDIO_F32LSB;
pub const AUDIO_U16SYS = switch (builtin.target.cpu.arch.endian()) {
    .little => AUDIO_U16LSB,
    .big => AUDIO_U16MSB,
};
pub const AUDIO_S16SYS = switch (builtin.target.cpu.arch.endian()) {
    .little => AUDIO_S16LSB,
    .big => AUDIO_S16MSB,
};
pub const AUDIO_S32SYS = switch (builtin.target.cpu.arch.endian()) {
    .little => AUDIO_S32LSB,
    .big => AUDIO_S32MSB,
};
pub const AUDIO_F32SYS = switch (builtin.target.cpu.arch.endian()) {
    .little => AUDIO_F32LSB,
    .big => AUDIO_F32MSB,
};

pub const AudioCallback = *const fn (
    userdata: ?*anyopaque,
    stream: [*c]u8,
    len: c_int,
) callconv(.c) void;

pub const AudioFormat = u16;

pub const AudioSpec = extern struct {
    freq: c_int,
    format: AudioFormat,
    channels: u8,
    silence: u8 = 0,
    samples: u16,
    size: u32 = undefined,
    callback: ?AudioCallback = null,
    userdata: ?*anyopaque = null,
};

pub const AudioDeviceId = u32;

pub fn openAudioDevice(
    maybe_device: ?[:0]const u8,
    iscapture: bool,
    desired: *const AudioSpec,
    obtained: *AudioSpec,
    allowed_changes: c_int,
) AudioDeviceId {
    return SDL_OpenAudioDevice(
        if (maybe_device) |device| device.ptr else null,
        if (iscapture) 1 else 0,
        desired,
        obtained,
        allowed_changes,
    );
}
extern fn SDL_OpenAudioDevice(
    device: ?[*:0]const u8,
    iscapture: c_int,
    desired: *const AudioSpec,
    obtained: *AudioSpec,
    allowed_changes: c_int,
) AudioDeviceId;

pub fn pauseAudioDevice(device: AudioDeviceId, pause: bool) void {
    SDL_PauseAudioDevice(device, if (pause) 1 else 0);
}
extern fn SDL_PauseAudioDevice(AudioDeviceId, pause: c_int) void;

pub fn queueAudio(
    comptime SampleType: type,
    device: AudioDeviceId,
    data: []const SampleType,
) Error!void {
    if (SDL_QueueAudio(device, data.ptr, @sizeOf(SampleType) * @as(u32, @intCast(data.len))) != 0) {
        return makeError();
    }
}
extern fn SDL_QueueAudio(AudioDeviceId, data: *const anyopaque, len: u32) c_int;

pub const getQueuedAudioSize = SDL_GetQueuedAudioSize;
extern fn SDL_GetQueuedAudioSize(AudioDeviceId) u32;

/// `pub fn clearQueueAudio(device: AudioDeviceId) void`
pub const clearQueuedAudio = SDL_ClearQueuedAudio;
extern fn SDL_ClearQueuedAudio(AudioDeviceId) void;

//--------------------------------------------------------------------------------------------------
//
// Thread Management (SDL_thread.h)
//
//--------------------------------------------------------------------------------------------------
// TODO

//--------------------------------------------------------------------------------------------------
//
// Thread Synchronization Primitives (SDL_mutex.h)
//
//--------------------------------------------------------------------------------------------------
// TODO

//--------------------------------------------------------------------------------------------------
//
// Atomic Operations (SDL_atomic.h)
//
//--------------------------------------------------------------------------------------------------
// TODO

//--------------------------------------------------------------------------------------------------
//
// Timer Support (SDL_timer.h)
//
//--------------------------------------------------------------------------------------------------
/// `pub fn getPerformanceCounter() u64`
pub const getPerformanceCounter = SDL_GetPerformanceCounter;
extern fn SDL_GetPerformanceCounter() u64;

/// `pub fn getPerformanceFrequency() u64`
pub const getPerformanceFrequency = SDL_GetPerformanceFrequency;
extern fn SDL_GetPerformanceFrequency() u64;

/// `pub fn delay(ms: u32) void`
pub const delay = SDL_Delay;
extern fn SDL_Delay(ms: u32) void;

pub const getTicks = SDL_GetTicks;
extern fn SDL_GetTicks() u32;

//--------------------------------------------------------------------------------------------------
//
// Filesystem Paths (SDL_filesystem.h)
//
//--------------------------------------------------------------------------------------------------
pub fn getBasePath() ?[]const u8 {
    return if (SDL_GetBasePath()) |path| std.mem.span(path) else null;
}
extern fn SDL_GetBasePath() [*c]const u8;

pub fn getPrefPath(org: [:0]const u8, app: [:0]const u8) ?[]const u8 {
    return if (SDL_GetPrefPath(org.ptr, app.ptr)) |path| std.mem.span(path) else null;
}
extern fn SDL_GetPrefPath(org: [*c]const u8, app: [*c]const u8) [*c]const u8;

//--------------------------------------------------------------------------------------------------
//
// File I/O Abstraction (SDL_rwops.h)
//
//--------------------------------------------------------------------------------------------------
pub fn rwClose(context: *anyopaque) void {
    _ = SDL_RWclose(context);
}
extern fn SDL_RWclose(context: *anyopaque) c_int;

pub fn rwFromConstMem(mem: []const u8) !*anyopaque {
    return SDL_RWFromConstMem(mem.ptr, @intCast(mem.len));
}
extern fn SDL_RWFromConstMem(mem: [*c]const u8, size: c_int) *anyopaque;

pub fn rwFromFile(file: [:0]const u8, mode: [:0]const u8) !*anyopaque {
    return SDL_RWFromFile(file.ptr, mode.ptr) orelse makeError();
}
extern fn SDL_RWFromFile(file: [*c]const u8, mode: [*c]const u8) ?*anyopaque;

pub fn rwRead(context: *anyopaque, buffer: []u8) usize {
    return SDL_RWread(context, buffer.ptr, @sizeOf(u8), buffer.len);
}
extern fn SDL_RWread(context: *anyopaque, ptr: [*c]u8, size: usize, maxnum: usize) usize;

pub fn rwSize(context: *anyopaque) !usize {
    const result = SDL_RWsize(context);
    if (result < 0) return makeError();
    return @intCast(result);
}
extern fn SDL_RWsize(context: *anyopaque) i64;

//--------------------------------------------------------------------------------------------------
//
// Shared Object Loading and Function Lookup (SDL_loadso.h)
//
//--------------------------------------------------------------------------------------------------
// TODO

//--------------------------------------------------------------------------------------------------
//
// Platform Detection (SDL_platform.h)
//
//--------------------------------------------------------------------------------------------------
// TODO

//--------------------------------------------------------------------------------------------------
//
// CPU Feature Detection (SDL_cpuinfo.h)
//
//--------------------------------------------------------------------------------------------------
// TODO

//--------------------------------------------------------------------------------------------------
//
// Byte Order and Byte Swapping (SDL_endian.h)
//
//--------------------------------------------------------------------------------------------------
// TODO

//--------------------------------------------------------------------------------------------------
//
// Bit Manipulation (SDL_bits.h)
//
//--------------------------------------------------------------------------------------------------
// TODO

//--------------------------------------------------------------------------------------------------
//
// Power Management Status (SDL_power.h)
//
//--------------------------------------------------------------------------------------------------
// TODO

//--------------------------------------------------------------------------------------------------
//
// Message boxes (SDL_messagebox.h)
//
//--------------------------------------------------------------------------------------------------
pub const MessageBoxFlags = packed struct(u32) {
    err: bool = false,
    warning: bool = false,
    information: bool = false,
    buttons_left_to_right: bool = false,
    buttons_right_to_left: bool = false,
    __unused: u27 = 0,
};

pub fn showSimpleMessageBox(
    flags: MessageBoxFlags,
    title: [:0]const u8,
    message: [:0]const u8,
    window: ?*Window,
) Error!void {
    if (SDL_ShowSimpleMessageBox(flags, title, message, window) < 0) return makeError();
}
extern fn SDL_ShowSimpleMessageBox(
    flags: MessageBoxFlags,
    title: ?[*:0]const u8,
    message: ?[*:0]const u8,
    window: ?*Window,
) Bool;

//--------------------------------------------------------------------------------------------------
//
// Platform-specific Functionality (SDL_system.h)
//
//--------------------------------------------------------------------------------------------------
// TODO

//--------------------------------------------------------------------------------------------------
//
// Standard Library Functionality (SDL_stdinc.h)
//
//--------------------------------------------------------------------------------------------------
pub const Bool = c_int;
pub const False = @as(Bool, 0);
pub const True = @as(Bool, 1);

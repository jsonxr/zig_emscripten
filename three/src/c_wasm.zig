pub const c = @cImport({
    @cDefine("WGPU_ALLOW_EMSCRIPTEN", "1");
    @cInclude("emscripten.h");
    @cInclude("emscripten/html5.h");
    @cInclude("webgpu/webgpu.h");
    @cInclude("emscripten/html5_webgpu.h");
    @cDefine("GLFW_INCLUDE_NONE", "1");
    @cInclude("GLFW/glfw3.h");
});

pub const c = @cImport({
    @cInclude("webgpu/webgpu.h");
    @cDefine("GLFW_INCLUDE_NONE", "1");
    @cInclude("GLFW/glfw3.h");
    @cInclude("webgpu/webgpu_glfw.h");
    //@cInclude("glfw3webgpu.h");
});

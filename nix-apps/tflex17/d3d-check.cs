using System;
using System.Runtime.InteropServices;
class D3dCheck {
    [DllImport("d3d11.dll")]
    static extern int D3D11CreateDevice(IntPtr adapter, uint type, IntPtr software, uint flags,
        uint[] levels, uint count, uint sdkVersion, out IntPtr device, out uint level, out IntPtr context);
    [DllImport("d3dcompiler_47.dll", CharSet=CharSet.Ansi)]
    static extern int D3DCompile(string source, UIntPtr length, string name, IntPtr defines,
        IntPtr include, string entry, string target, uint flags1, uint flags2, out IntPtr code, out IntPtr errors);
    static int Main() {
        IntPtr device,context;
        uint level;
        uint[] levels={0xb000,0xa100,0xa000};
        int hr=D3D11CreateDevice(IntPtr.Zero,1,IntPtr.Zero,0,levels,(uint)levels.Length,7,out device,out level,out context);
        Console.WriteLine("D3D11_HRESULT=0x"+hr.ToString("X8"));
        Console.WriteLine("D3D_FEATURE_LEVEL=0x"+level.ToString("X4"));
        if (context!=IntPtr.Zero) Marshal.Release(context);
        if (device!=IntPtr.Zero) Marshal.Release(device);
        string source="float4 main(): SV_TARGET {return float4(1,0,0,1);}";
        IntPtr code,errors;
        int shaderHr=D3DCompile(source,(UIntPtr)source.Length,"test.hlsl",IntPtr.Zero,IntPtr.Zero,"main","ps_4_0",0,0,out code,out errors);
        Console.WriteLine("D3DCOMPILE_HRESULT=0x"+shaderHr.ToString("X8"));
        if (code!=IntPtr.Zero) Marshal.Release(code);
        if (errors!=IntPtr.Zero) Marshal.Release(errors);
        return hr>=0 && shaderHr>=0 ? 0 : 1;
    }
}

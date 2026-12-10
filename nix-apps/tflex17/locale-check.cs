using System;
using System.Globalization;
using System.Runtime.InteropServices;
using System.Text;
class LocaleCheck {
    [DllImport("kernel32.dll")] static extern uint GetACP();
    [DllImport("kernel32.dll")] static extern uint GetOEMCP();
    [DllImport("kernel32.dll")] static extern uint GetSystemDefaultLCID();
    [DllImport("kernel32.dll")] static extern uint GetUserDefaultLCID();
    [DllImport("kernel32.dll", ExactSpelling=true)] static extern int MultiByteToWideChar(uint cp, uint flags, byte[] input, int length, IntPtr output, int capacity);
    static int Main() {
        Console.WriteLine("ACP=" + GetACP());
        Console.WriteLine("OEMCP=" + GetOEMCP());
        Console.WriteLine("SYSTEM_LCID=0x" + GetSystemDefaultLCID().ToString("X4"));
        Console.WriteLine("USER_LCID=0x" + GetUserDefaultLCID().ToString("X4"));
        Console.WriteLine("CULTURE=" + CultureInfo.CurrentCulture.Name);
        Console.WriteLine("DEFAULT_ENCODING=" + Encoding.Default.CodePage);
        string expected="\u041e\u0444\u043e\u0440\u043c\u043b\u0435\u043d\u0438\u0435";
        byte[] bytes=Encoding.GetEncoding(1251).GetBytes(expected);
        bool matches;
        IntPtr decoded=Marshal.AllocHGlobal(256);
        try {
            int count=MultiByteToWideChar(0,0,bytes,bytes.Length,decoded,128);
            matches=count==expected.Length && Marshal.PtrToStringUni(decoded,count)==expected;
        } finally { Marshal.FreeHGlobal(decoded); }
        Console.WriteLine("CP1251_ANSI_MATCH=" + matches);
        return GetACP()==1251 && matches ? 0 : 2;
    }
}

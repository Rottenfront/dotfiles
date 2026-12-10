using System;
class Check {
    static int Main() {
        Console.WriteLine("CLR=" + Environment.Version + "; bits=" + (IntPtr.Size * 8));
        var type = Type.GetTypeFromProgID("ADODB.Connection");
        if (type == null) return 2;
        var connection = Activator.CreateInstance(type);
        Console.WriteLine("ADODB.Connection=OK");
        System.Runtime.InteropServices.Marshal.FinalReleaseComObject(connection);
        var automation = Type.GetType("System.Windows.Automation.TextPatternIdentifiers, UIAutomationTypes, Version=4.0.0.0, Culture=neutral, PublicKeyToken=31bf3856ad364e35", true);
        System.Runtime.CompilerServices.RuntimeHelpers.RunClassConstructor(automation.TypeHandle);
        Console.WriteLine("UIAutomationCore=OK");
        return 0;
    }
}

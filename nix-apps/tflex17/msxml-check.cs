using System;
using System.Reflection;
using System.Runtime.InteropServices;
class MsxmlCheck {
    static int Main() {
        foreach (string version in new string[]{"3.0","6.0"}) {
            Type type=Type.GetTypeFromProgID("Msxml2.DOMDocument."+version,true);
            object doc=Activator.CreateInstance(type);
            try {
                string text="\u041e\u0444\u043e\u0440\u043c\u043b\u0435\u043d\u0438\u0435";
                bool loaded=(bool)type.InvokeMember("loadXML",BindingFlags.InvokeMethod,null,doc,new object[]{"<LibrariesGroup><Name>"+text+"</Name></LibrariesGroup>"});
                object root=type.InvokeMember("documentElement",BindingFlags.GetProperty,null,doc,null);
                string actual=(string)root.GetType().InvokeMember("text",BindingFlags.GetProperty,null,root,null);
                bool correct=loaded && actual==text;
                Console.WriteLine("MSXML_"+version+"_CYRILLIC="+correct);
                Marshal.FinalReleaseComObject(root);
                if (!correct) return 1;
            } finally { Marshal.FinalReleaseComObject(doc); }
        }
        return 0;
    }
}

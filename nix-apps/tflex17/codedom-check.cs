using System;
using System.CodeDom.Compiler;
using Microsoft.CSharp;
class CodeDomCheck {
    static int Main() {
        Console.WriteLine("Runtime=" + System.Runtime.InteropServices.RuntimeEnvironment.GetRuntimeDirectory());
        try {
            using (var provider = new CSharpCodeProvider()) {
                var options = new CompilerParameters();
                options.GenerateInMemory = true;
                var result = provider.CompileAssemblyFromSource(options, "public class Generated { public static int Value() { return 42; } }");
                foreach (CompilerError error in result.Errors) Console.WriteLine(error);
                if (result.Errors.HasErrors) return 2;
                Console.WriteLine("CODEDOM=" + result.CompiledAssembly.GetType("Generated").GetMethod("Value").Invoke(null, null));
            }
            return 0;
        } catch (Exception error) {
            Console.WriteLine(error.ToString());
            for (Exception inner=error; inner!=null; inner=inner.InnerException) {
                var native = inner as System.ComponentModel.Win32Exception;
                if (native!=null) Console.WriteLine("NativeErrorCode="+native.NativeErrorCode);
            }
            return 1;
        }
    }
}

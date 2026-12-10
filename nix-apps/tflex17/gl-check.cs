using System;
using System.Runtime.InteropServices;
using System.Windows.Forms;

class GlCheck {
    [StructLayout(LayoutKind.Sequential)]
    struct Pfd {
        public ushort size, version;
        public uint flags;
        public byte pixelType, colorBits, redBits, redShift, greenBits, greenShift,
            blueBits, blueShift, alphaBits, alphaShift, accumBits, accumRedBits,
            accumGreenBits, accumBlueBits, accumAlphaBits, depthBits, stencilBits,
            auxBuffers, layerType, reserved;
        public uint layerMask, visibleMask, damageMask;
    }
    [DllImport("user32.dll")] static extern IntPtr GetDC(IntPtr hwnd);
    [DllImport("user32.dll")] static extern int ReleaseDC(IntPtr hwnd, IntPtr dc);
    [DllImport("gdi32.dll")] static extern int ChoosePixelFormat(IntPtr dc, ref Pfd pfd);
    [DllImport("gdi32.dll")] static extern bool SetPixelFormat(IntPtr dc, int format, ref Pfd pfd);
    [DllImport("opengl32.dll")] static extern IntPtr wglCreateContext(IntPtr dc);
    [DllImport("opengl32.dll")] static extern bool wglMakeCurrent(IntPtr dc, IntPtr context);
    [DllImport("opengl32.dll")] static extern bool wglDeleteContext(IntPtr context);
    [DllImport("opengl32.dll")] static extern IntPtr glGetString(uint name);
    [DllImport("opengl32.dll")] static extern void glViewport(int x, int y, int width, int height);
    [DllImport("opengl32.dll")] static extern void glClearColor(float r, float g, float b, float a);
    [DllImport("opengl32.dll")] static extern void glClear(uint mask);
    [DllImport("opengl32.dll")] static extern void glBegin(uint mode);
    [DllImport("opengl32.dll")] static extern void glColor3f(float r, float g, float b);
    [DllImport("opengl32.dll")] static extern void glVertex2f(float x, float y);
    [DllImport("opengl32.dll")] static extern void glEnd();
    [DllImport("opengl32.dll")] static extern uint glGetError();
    [DllImport("opengl32.dll")] static extern void glReadPixels(int x, int y, int w, int h, uint format, uint type, byte[] result);

    [STAThread]
    static int Main() {
        using (var window = new Form()) {
            window.Text = "T-FLEX OpenGL diagnostic";
            window.ShowInTaskbar = false;
            window.ClientSize = new System.Drawing.Size(64, 64);
            window.Show();
            Application.DoEvents();
            var dc = GetDC(window.Handle);
            var pfd = new Pfd {size=(ushort)Marshal.SizeOf(typeof(Pfd)), version=1,
                flags=0x25, colorBits=32, depthBits=24, stencilBits=8};
            int format = ChoosePixelFormat(dc, ref pfd);
            if (format == 0 || !SetPixelFormat(dc, format, ref pfd)) {
                Console.WriteLine("SetPixelFormat failed"); return 1;
            }
            var context = wglCreateContext(dc);
            if (context == IntPtr.Zero || !wglMakeCurrent(dc, context)) {
                Console.WriteLine("wglCreateContext/wglMakeCurrent failed"); return 2;
            }
            Console.WriteLine("GL_VENDOR=" + Marshal.PtrToStringAnsi(glGetString(0x1F00)));
            Console.WriteLine("GL_RENDERER=" + Marshal.PtrToStringAnsi(glGetString(0x1F01)));
            Console.WriteLine("GL_VERSION=" + Marshal.PtrToStringAnsi(glGetString(0x1F02)));
            Console.WriteLine("GLSL_VERSION=" + Marshal.PtrToStringAnsi(glGetString(0x8B8C)));
            glViewport(0, 0, 64, 64);
            glClearColor(0, 0, 1, 1);
            glClear(0x4000);
            glBegin(4);
            glColor3f(1, 0, 0);
            glVertex2f(-1, -1); glVertex2f(1, -1); glVertex2f(0, 1);
            glEnd();
            var pixel = new byte[4];
            glReadPixels(32, 32, 1, 1, 0x1908, 0x1401, pixel);
            uint error = glGetError();
            Console.WriteLine("GL_ERROR=" + error);
            Console.WriteLine("PIXEL=" + string.Join(",", pixel));
            wglMakeCurrent(IntPtr.Zero, IntPtr.Zero);
            wglDeleteContext(context);
            ReleaseDC(window.Handle, dc);
            return error == 0 && pixel[0] > 200 && pixel[2] < 30 ? 0 : 3;
        }
    }
}

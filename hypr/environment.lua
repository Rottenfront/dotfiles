hl.env('XCURSOR_SIZE', "24")
hl.env('HYPRCURSOR_SIZE', "24")

hl.env('QT_QPA_PLATFORMTHEME', "qt5ct:qt6ct")
hl.env('QT_WAYLAND_DISABLE_WINDOWDECORATION', "1")
hl.env('QT_AUTO_SCREEN_SCALE_FACTOR', "1")

hl.env('QT_QPA_PLATFORM', "wayland:xcb")
hl.env('SDL_VIDEODRIVER', "wayland,x11")
hl.env('PROTON_ENABLE_WAYLAND', "1")
hl.env('NIXOS_OZONE_WL', "1")
hl.env('WORDCRAFT_WAYLAND', "1")
hl.env('PDFCRAFT_WAYLAND', "1")
hl.env('PHOTOCRAFT_WAYLAND', "1")
hl.env('FILMCRAFT_WAYLAND', "1")
hl.env('GRIDCRAFT_WAYLAND', "1")

hl.env('GTK_IM_MODULE', "simple")

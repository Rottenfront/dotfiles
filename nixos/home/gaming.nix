{ pkgs, ... }:

{
  home.packages = with pkgs; [
    umu-launcher
  ];

  programs = {
    mangohud = {
      enable = true;
      settings = {
        position = "top-left";
        font_size = 18;
        width = 300;
        background_alpha = 0.5;

        gpu_stats = true;
        gpu_temp = true;
        gpu_power = true;
        cpu_stats = true;
        cpu_temp = true;
        cpu_power = true;
        fps = true;
        frametime = true;

        # The standard 50px graph includes min/max frametime labels.
        # Compact/horizontal layouts hide those labels.
        frame_timing = true;
        frame_timing_detailed = false;
        hud_compact = false;
        horizontal = false;

        # Display presentation/VSync status and Wine/Proton sync method.
        present_mode = true;
        winesync = true;

        fsr = true;
        resolution = true;
        display_server = true;
      };
    };
    lutris.enable = true;
  };
}

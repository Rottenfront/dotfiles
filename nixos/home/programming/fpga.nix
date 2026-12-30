{
  pkgs,
  ...
}:

{
  home.packages = with pkgs; [
    # FPGA
    (quartus-prime-lite.override {
      supportedDevices = [
        "Cyclone IV"
      ];

      # Includes the Questa FPGA simulator
      withQuesta = true;
    })
    verilator
    yosys
    iverilog # verilog HDL
    slang-server # SystemVerilog completion, navigation, and diagnostics
    verible # SystemVerilog formatter
    gtkwave
  ];
}

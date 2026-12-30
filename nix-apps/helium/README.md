# Helium Browser

This standalone flake is based on [schembriaiden/helium-browser-nix-flake](https://github.com/schembriaiden/helium-browser-nix-flake) at commit `4166bc4`.

Run Helium from the dotfiles root:

```sh
nix run path:./nix-apps/helium
```

On Linux, Helium uses the Nixpkgs Vulkan loader to discover the system's Vulkan drivers, including the NVIDIA driver when installed and configured. The wrapper adds Mesa's Vulkan drivers, including Lavapipe, when the NixOS driver directory is absent. The release's ANGLE and SwiftShader libraries are kept alongside the browser. The Khronos validation layer is available for diagnostics and can be requested with `VK_INSTANCE_LAYERS=VK_LAYER_KHRONOS_validation`.

To try the ANGLE Vulkan backend, quit any running Helium instance and launch:

```sh
nix run path:./nix-apps/helium -- --use-gl=angle --use-angle=vulkan
```

Open `chrome://gpu` to see which renderer Helium selected.

The bundled SwiftShader driver lacks the Vulkan Wayland surface extension required by ANGLE on Wayland.

{
  fetchFromGitHub,
  kernel,
  kernelModuleMakeFlags,
  lib,
  stdenv,
}:

stdenv.mkDerivation {
  pname = "aic8800d80";
  version = "unstable-2026-12-29";

  src = fetchFromGitHub {
    owner = "shenmintao";
    repo = "aic8800d80";
    rev = "0653fa1324d42681bc3cfdc5aaf649c01f229f53";
    hash = "sha256-bO6g3UzI5e51aClJSj5OxTJGQSgQPCi/20Y53q41b9o=";
  };

  outputs = [
    "out"
    "firmware"
  ];

  nativeBuildInputs = kernel.moduleBuildDependencies;
  enableParallelBuilding = true;

  makeFlags = kernelModuleMakeFlags ++ [
    "KDIR=${kernel.dev}/lib/modules/${kernel.modDirVersion}/build"
    "CONFIG_USE_FW_REQUEST=y"
    "CONFIG_AIC_ZLP_QUIRK=n"
    "INSTALL_MOD_PATH=${placeholder "out"}"
  ];

  buildFlags = [
    "-C"
    "drivers/aic8800"
  ];

  # Kbuild installs the module certificates required by NixOS.
  installTargets = [ "modules_install" ];
  installFlags = [
    "-C"
    "${kernel.dev}/lib/modules/${kernel.modDirVersion}/build"
    "M=$(PWD)/drivers/aic8800"
  ];

  postInstall = ''
    mkdir -p "$firmware/lib/firmware"
    cp -r fw/aic8800D80 "$firmware/lib/firmware/"
  '';

  meta = {
    description = "Linux Wi-Fi driver and firmware for the AIC8800D80 USB adapter";
    homepage = "https://github.com/shenmintao/aic8800d80";
    platforms = lib.platforms.linux;
  };
}

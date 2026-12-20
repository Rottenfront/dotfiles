{ pkgs ? import <nixpkgs> { } }:

let
  inherit (pkgs) lib stdenv;

  version = "1.0.16";
  outPath = builtins.placeholder "out";

  runtimeLibs = lib.makeLibraryPath [
    pkgs.glibc
    (pkgs.lib.getLib pkgs.curl)
    (pkgs.lib.getLib pkgs.protobuf_32)
    (pkgs.lib.getLib pkgs.util-linux)
    pkgs.stdenv.cc.cc.lib
  ];
in
stdenv.mkDerivation {
  pname = "fastflowlm";
  inherit version;

  src = pkgs.fetchurl {
    url = "https://github.com/ROCm/FastFlowLM/releases/download/v${version}/fastflowlm_${version}_linux.tar.gz";
    hash = "sha256-hPs0lgTu8Otz9u66164WjPEJ+OFLHftPpEvW/dASsdk=";
  };

  sourceRoot = ".";

  nativeBuildInputs = [
    pkgs.patchelf
  ];

  dontConfigure = true;
  dontBuild = true;
  dontStrip = true;
  dontPatchELF = true;

  installPhase = ''
    runHook preInstall

    root=$out/lib/fastflowlm
    mkdir -p $root $out/bin $root/compat
    cp -a flm-real lib xclbins share include \
      model_list.json model_info.json \
      LICENSE_RUNTIME.txt LICENSE_BINARY.txt THIRD_PARTY_NOTICES.txt \
      $root/

    chmod -R u+w $root

    for f in ${pkgs.lib.getLib pkgs.protobuf_32}/lib/libprotobuf.so.32.*; do
      ln -s "$f" $root/compat/libprotobuf.so.32
      break
    done

    patchelf --set-interpreter ${stdenv.cc.bintools.dynamicLinker} $root/flm-real

    cat > $out/bin/flm <<'EOF'
    #!${pkgs.runtimeShell}
    export XILINX_XRT="${outPath}/lib/fastflowlm"
    export LD_LIBRARY_PATH="${outPath}/lib/fastflowlm/lib/x86_64-linux-gnu:${outPath}/lib/fastflowlm/lib:${outPath}/lib/fastflowlm/compat:${runtimeLibs}''${LD_LIBRARY_PATH:+:$LD_LIBRARY_PATH}"
    exec "${outPath}/lib/fastflowlm/flm-real" "$@"
    EOF
    chmod 755 $out/bin/flm

    runHook postInstall
  '';

  doInstallCheck = true;
  installCheckPhase = ''
    runHook preInstallCheck
    FLM_DISABLE_UPDATE_CHECK=1 $out/bin/flm port | grep -q 52625
    runHook postInstallCheck
  '';

  meta = {
    description = "FastFlowLM runtime and CLI for AMD Ryzen AI NPUs";
    homepage = "https://github.com/ROCm/FastFlowLM";
    platforms = [ "x86_64-linux" ];
    mainProgram = "flm";
  };
}

{ pkgs }:
let
  llamaSrc = pkgs.fetchzip {
    url = "https://github.com/ggml-org/llama.cpp/archive/fb8774a79f7138415cb6d48d5fc85c632bfcdc0f.tar.gz";
    sha256 = "0ihjvw8cyplc49a2h0jhhh90n0vj11j0k3khhf6409b01k77mhv5";
  };
  zestSrc = pkgs.fetchzip {
    url = "https://github.com/Cyronius/zest/archive/fdfbe8378188b9f50b50340e68d12a7d7ddbc8ff.tar.gz";
    sha256 = "040mi88vyf422ygmryf01wxihgm412v3zra4sla6rfyn6y09i13z";
  };
  xrtBase = pkgs.fetchurl {
    url = "https://ppa.launchpadcontent.net/lemonade-team/stable/ubuntu/pool/main/x/xrt/libxrt2_2.25.0-4~noble1_amd64.deb";
    sha256 = "62e568509034c9bf89b4fbff7bea71ab555e6b5b4e87f25cf8aec93066218e8a";
  };
  xrtNpu = pkgs.fetchurl {
    url = "https://ppa.launchpadcontent.net/lemonade-team/stable/ubuntu/pool/main/x/xrt/libxrt-npu2_2.25.0-4~noble1_amd64.deb";
    sha256 = "dfe9fa9eb41800164392ea3c8dcdba8feca91e0d2264a8f1ad83a7087e03d8cb";
  };
in
rec {
  xrt = pkgs.stdenv.mkDerivation {
    pname = "qwen-xrt-npu";
    version = "2.25.0";
    dontUnpack = true;
    nativeBuildInputs = [
      pkgs.dpkg
      pkgs.autoPatchelfHook
    ];
    buildInputs = [
      pkgs.stdenv.cc.cc.lib
      pkgs.util-linux
    ]
    ++ [ pkgs.udev ];
    installPhase = ''
      runHook preInstall
      mkdir -p "$out"
      dpkg-deb -x ${xrtBase} "$out"
      dpkg-deb -x ${xrtNpu} "$out"
      runHook postInstall
    '';
  };

  llama = pkgs.stdenv.mkDerivation {
    pname = "llama-cpp-qwen4";
    version = "2026-12-05";
    src = llamaSrc;
    nativeBuildInputs = [
      pkgs.cmake
      pkgs.ninja
      pkgs.pkg-config
      pkgs.shaderc
    ];
    buildInputs = [
      pkgs.vulkan-headers
      pkgs.vulkan-loader
      pkgs.openssl
      pkgs.util-linux
    ];
    dontUseCmakeConfigure = true;
    configurePhase = ''
      runHook preConfigure
      cmake -S . -B build -G Ninja \
        -DCMAKE_BUILD_TYPE=Release -DCMAKE_INSTALL_PREFIX="$out" \
        -DCMAKE_BUILD_WITH_INSTALL_RPATH=ON '-DCMAKE_INSTALL_RPATH=$ORIGIN' \
        -DBUILD_SHARED_LIBS=ON -DGGML_NATIVE=OFF \
        -DGGML_CPU_ALL_VARIANTS=ON -DGGML_BACKEND_DL=ON \
        -DGGML_VULKAN=ON -DLLAMA_OPENSSL=ON \
        -DLLAMA_BUILD_UI=OFF -DLLAMA_BUILD_TESTS=OFF \
        -DLLAMA_BUILD_EXAMPLES=OFF -DLLAMA_BUILD_SERVER=ON
      runHook postConfigure
    '';
    buildPhase = ''
      runHook preBuild
      cmake --build build --parallel "$NIX_BUILD_CORES"
      runHook postBuild
    '';
    installPhase = ''
      runHook preInstall
      mkdir -p "$out/bin"
      cp -a build/bin/. "$out/bin/"
      runHook postInstall
    '';
  };

  llamaZest = pkgs.stdenv.mkDerivation {
    pname = "llama-cpp-zest";
    version = "2026-12-05";
    src = zestSrc;
    nativeBuildInputs = [
      pkgs.cmake
      pkgs.ninja
      pkgs.patchelf
    ];
    buildInputs = [ pkgs.util-linux ];
    # Keep Zest's RoPE calculation in sync with the pinned ggml API, including
    # the truncate flag in its cached table's key.
    postPatch = ''
      substituteInPlace src/xdna-exec.cpp \
        --replace-fail 'key_par[8]' 'key_par[9]' \
        --replace-fail 'const float par[8]' 'const float par[9]' \
        --replace-fail '(float) n_ctx_orig };' '(float) n_ctx_orig, (float) ggml_rope_get_truncate(n) };' \
        --replace-fail 'par[4], par[5], corr);' 'par[4], par[5], ggml_rope_get_truncate(n), corr);'
    '';
    dontUseCmakeConfigure = true;
    configurePhase = ''
      runHook preConfigure
      mkdir dist
      cp -a ${llama}/bin/. dist/
      chmod -R u+w dist
      cmake -S . -B build -G Ninja -DCMAKE_BUILD_TYPE=Release \
        -DGGML_DIST="$PWD/dist" -DGGML_HEADERS="${llamaSrc}/ggml"
      runHook postConfigure
    '';
    buildPhase = ''
      runHook preBuild
      cmake --build build --parallel "$NIX_BUILD_CORES"
      export LD_LIBRARY_PATH="$PWD/dist''${LD_LIBRARY_PATH:+:$LD_LIBRARY_PATH}"
      ctest --test-dir build --output-on-failure \
        -R '^(insts-gen|split-default|bfp16-pack|qtile-pack)$'
      runHook postBuild
    '';
    installPhase = ''
      runHook preInstall
      mkdir -p "$out/bin"
      cp -a dist/. "$out/bin/"
      # We ship build-tree binaries together so Zest can find its sibling
      # launcher, libraries, and kernels. Replace their build-tree lookup path.
      while IFS= read -r -d $'\0' file; do
        if patchelf --print-rpath "$file" >/dev/null 2>&1; then
          patchelf --add-rpath "$out/bin" "$file"
        fi
      done < <(find "$out/bin" -type f -print0)
      runHook postInstall
    '';
  };
}

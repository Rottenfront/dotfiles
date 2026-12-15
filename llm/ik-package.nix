{
  pkgs,
  vulkan ? true,
}:
pkgs.stdenv.mkDerivation {
  pname = "ik-llama-cpp";
  version = "2026-12-05-22b378f";
  src = pkgs.fetchzip {
    url = "https://github.com/ikawrakow/ik_llama.cpp/archive/22b378fed090de9fa9e4f74c711e0472be2b97e3.tar.gz";
    sha256 = "03xiys7i8a66kzfs8qjxbg7zpn62hrs1s0yyzc20s8jxppxh6zbp";
  };
  nativeBuildInputs = [
    pkgs.cmake
    pkgs.ninja
    pkgs.pkg-config
  ]
  ++ pkgs.lib.optional vulkan pkgs.shaderc;
  buildInputs = pkgs.lib.optionals vulkan [
    pkgs.vulkan-headers
    pkgs.vulkan-loader
  ];
  dontUseCmakeConfigure = true;
  configurePhase = ''
    runHook preConfigure
    cmake -S . -B build -G Ninja \
      -DCMAKE_BUILD_TYPE=Release -DCMAKE_INSTALL_PREFIX="$out" \
      -DCMAKE_C_FLAGS=-march=znver5 -DCMAKE_CXX_FLAGS=-march=znver5 \
      -DBUILD_SHARED_LIBS=OFF -DGGML_NATIVE=OFF \
      -DGGML_AVX=ON -DGGML_AVX2=ON -DGGML_FMA=ON -DGGML_F16C=ON \
      -DGGML_AVX512=ON -DGGML_AVX512_VBMI=ON \
      -DGGML_AVX512_VNNI=ON -DGGML_AVX512_BF16=ON \
      -DGGML_VULKAN=${if vulkan then "ON" else "OFF"} \
      -DLLAMA_CURL=OFF -DLLAMA_BUILD_TESTS=OFF \
      -DLLAMA_BUILD_EXAMPLES=ON -DLLAMA_BUILD_SERVER=ON
    runHook postConfigure
  '';
  buildPhase = ''
    runHook preBuild
    cmake --build build --parallel 6 \
      --target llama-server llama-cli llama-bench llama-quantize
    runHook postBuild
  '';
  installPhase = ''
    runHook preInstall
    mkdir -p "$out/bin"
    for tool in llama-server llama-cli llama-bench llama-quantize; do
      cp "build/bin/$tool" "$out/bin/$tool"
      ln -s "$tool" "$out/bin/ik-$tool"
    done
    runHook postInstall
  '';
}

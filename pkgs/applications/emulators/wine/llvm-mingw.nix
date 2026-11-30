{
  lib,
  stdenvNoCC,
  fetchurl,
  autoPatchelfHook,
  zlib,
  stdenv,
}:

# Used as a workaround for mingw-ucrt-aarch64.
# compiler-rt due to pthread.h not being found during cross-build.

let
  version = "20260421";

  hostArch =
    if stdenv.hostPlatform.isDarwin then "universal" else stdenv.hostPlatform.parsed.cpu.name;

  hostRelease =
    if stdenv.hostPlatform.isDarwin then
      "macos-${hostArch}"
    else if stdenv.hostPlatform.isLinux then
      "ubuntu-22.04-${hostArch}"
    else
      throw "llvm-mingw: unsupported host platform ${stdenv.hostPlatform.system}";

  hashes = {
    aarch64-darwin = "sha256-vYWjl1cjgVzvKNu9LKLLDJJvazSKEqBFPzn3ryc8s/c=";
    aarch64-linux = "sha256-6c+lqTKQy4Utxaa5DM3iVUA6YzMmSL4XFHDKPBrTeCg=";
    x86_64-linux = "sha256-+LjM53mv/qtHvK7Gzm6edosWYJSjZhI+9kstCzicwSE=";
  };
in
stdenvNoCC.mkDerivation {
  pname = "llvm-mingw-${hostArch}";
  inherit version;

  src = fetchurl {
    url = "https://github.com/mstorsjo/llvm-mingw/releases/download/${version}/llvm-mingw-${version}-ucrt-${hostRelease}.tar.xz";
    hash = hashes.${stdenv.hostPlatform.system};
  };

  nativeBuildInputs = lib.optionals stdenv.hostPlatform.isElf [ autoPatchelfHook ];
  buildInputs = [
    (lib.getLib stdenv.cc.cc) # libstdc++
    zlib
  ];

  dontConfigure = true;
  dontBuild = true;

  installPhase = ''
    runHook preInstall

    mkdir -p $out
    cp -r * $out/

    runHook postInstall
  '';

  autoPatchelfIgnoreMissingDeps = [ "*.dll" ];
  dontStrip = true;

  meta = {
    description = "LLVM/Clang/LLD-based mingw-w64 toolchain (prebuilt)";
    homepage = "https://github.com/mstorsjo/llvm-mingw";
    license = lib.licenses.zlib;
    platforms = [
      "aarch64-darwin"
      "aarch64-linux"
      "x86_64-linux"
    ];
    sourceProvenance = with lib.sourceTypes; [ binaryNativeCode ];
  };
}

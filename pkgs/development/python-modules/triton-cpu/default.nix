{
  lib,
  stdenv,
  python,
  buildPythonPackage,
  setuptools,
  pybind11,
  fetchFromGitHub,
  cmake,
  ninja,
  nanobind,
  git,
  fetchurl,
  unzip,
  autoPatchelfHook,
  runCommand,
  libxml2,
  ncurses,
  zlib,

}:
let
  sleef = fetchFromGitHub {
    owner = "shibatch";
    repo = "sleef";
    rev = "93f04d869471ce4d007abaebb8c6a7bc62749f61";
    hash = "sha256-jLRXt8BYzfSUSIFUm1Jvw7KGk0k8yQknP2p66oAoUXw=";
  };

  llvmArchive = fetchurl {
    url = "https://oaitriton.blob.core.windows.net/public/llvm-builds/llvm-18f9e623-ubuntu-x64-2.tar.gz";
    hash = "sha256-eoxQUReQVfa20qbbqkKX0v8s9uiovxd1GOvCzquduM0=";
  };

  llvm = stdenv.mkDerivation {
    pname = "triton-llvm";
    version = "18f9e623";
    src = llvmArchive;
    nativeBuildInputs = [ autoPatchelfHook ];
    buildInputs = [
      stdenv.cc.cc.lib
      zlib
    ];
    dontConfigure = true;
    dontBuild = true;
    installPhase = ''
      mkdir -p "$out"
      cp -a . "$out/"
      test -d "$out/include"
      test -d "$out/lib"
      test -x "$out/bin/FileCheck"
    '';
  };

  jsonArchive = fetchurl {
    url = "https://github.com/nlohmann/json/releases/download/v3.11.3/include.zip";
    hash = "sha256-oiRh0TEZrFx48gXT3x2xNAPljOG7F5TtyTE2dzE/Sp0=";
  };

  json =
    runCommand "triton-json"
      {
        nativeBuildInputs = [ unzip ];
      }
      ''
        mkdir -p "$out"
        unzip -q "${jsonArchive}" -d "$out"
        test -d "$out/include/nlohmann"
      '';
in
buildPythonPackage (finalAttrs: {
  pname = "triton-cpu";
  version = "3.9.0rc1";
  pyproject = true;
  src = fetchFromGitHub {
    owner = "triton-lang";
    repo = "triton-cpu";
    tag = "v${finalAttrs.version}";
    hash = "sha256-qyd/OErzL7z7Y7xS+CfbrpH4wgyUAbiTaWz62A8aw78=";
  };

  build-system = [
    setuptools
    nanobind
  ];
  nativeBuildInputs = [
    cmake
    ninja
    git
  ];
  buildInputs = [
    libxml2.dev
    ncurses
    zlib
  ];
  dontUseCmakeConfigure = true;
  env = {
    TRITON_OFFLINE_BUILD = "1";
    TRITON_BUILD_PROTON = "OFF";
    LLVM_SYSPATH = "${llvm}";
    JSON_SYSPATH = "${json}";
  };
  preBuild = ''
    export TRITON_HOME="$TMPDIR"
  '';
  postPatch = ''
    rm -rf third_party/sleef
    cp -r ${sleef} third_party/sleef
    chmod -R u+w third_party/sleef

    substituteInPlace pyproject.toml \
    --replace-fail 'cmake>=3.20,<4.0' 'cmake>=3.20' \
    --replace-fail 'nanobind==2.10.2' 'nanobind'
  '';
  pythonImportsCheck = [ "triton" ];
})

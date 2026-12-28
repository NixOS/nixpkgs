{
  lib,
  boost,
  cmake,
  fetchFromGitHub,
  fetchpatch,
  libffi,
  libxml2,
  llvmPackages,
  spdlog,
  testers,
  nix-update-script,
}:

let
  stdenv = llvmPackages.stdenv;
in
stdenv.mkDerivation (finalAttrs: {
  pname = "wasmedge";
  version = "0.18.1";

  src = fetchFromGitHub {
    owner = "WasmEdge";
    repo = "WasmEdge";
    tag = finalAttrs.version;
    hash = "sha256-tunENVndk+bhZ55hiRUSdm8EXljJMuKY0VBZ+EGYB9M=";
  };

  strictDeps = true;
  __structuredAttrs = true;

  patches = [
  ];

  nativeBuildInputs = [
    cmake
    llvmPackages.bintools
  ];

  buildInputs = [
    boost
    libffi
    libxml2
    llvmPackages.lld
    llvmPackages.llvm
    spdlog
  ];

  cmakeFlags = lib.optionals stdenv.hostPlatform.isDarwin [
    "-DWASMEDGE_FORCE_DISABLE_LTO=ON"
  ];

  postPatch = ''
    echo -n $version > VERSION
  '';

  passthru = {
    tests = {
      version = testers.testVersion {
        package = finalAttrs.finalPackage;
      };
    };
    updateScript = nix-update-script { };
  };

  meta = {
    homepage = "https://wasmedge.org/";
    description = "Lightweight, high-performance, and extensible WebAssembly runtime for cloud native, edge, and decentralized applications";
    changelog = "https://github.com/WasmEdge/WasmEdge/releases/tag/${finalAttrs.src.tag}";
    license = lib.licenses.asl20;
    mainProgram = "wasmedge";
    maintainers = with lib.maintainers; [ ilkecan ];
    platforms = lib.platforms.all;
  };
})

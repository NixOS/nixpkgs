{
  lib,
  stdenv,
  cmake,
  fetchFromGitHub,
  fetchurl,
  gitMinimal,
  nix-update-script,
  oniguruma,
  onnxruntime,
  openssl,
  patchelf,
  pdfium,
  pkg-config,
  rustPlatform,
  versionCheckHook,
  zstd,
  _experimental-update-script-combinators,
}:

let
  librusty-v8 = import ./librusty_v8.nix { inherit fetchurl stdenv; };
  # Upstream ships Linux ARM64 without OCR; macOS keeps OCR via ONNX Runtime.
  enableOcr = builtins.elem stdenv.hostPlatform.system [
    "x86_64-linux"
    "aarch64-darwin"
  ];
  sharedLib = stdenv.hostPlatform.extensions.sharedLibrary;
in
rustPlatform.buildRustPackage (finalAttrs: {
  pname = "donsetch";
  version = "5.8.1";

  src = fetchFromGitHub {
    owner = "dondai44423";
    repo = "donsetch";
    tag = "v${finalAttrs.version}";
    hash = "sha256-2pZ6TAtfgk4DznK5EfCKRuxBze4vi1G3ThMz9trqHqo=";
  };

  cargoHash = "sha256-bTV/TUIRx6EjnTmzNjTuD66PkJIGfncGJ0DZnzpZgew=";

  # Upstream build.rs only supports shared PDFium on Windows/Android; the
  # Nixpkgs pdfium package is a shared library, so let it opt in on Linux/macOS.
  patches = [ ./pdfium-shared.patch ];

  __structuredAttrs = true;

  buildFeatures = lib.optional enableOcr "ocr" ++ [ "http" ];

  nativeBuildInputs = [
    cmake
    gitMinimal # btls-sys initializes and patches its bundled BoringSSL checkout with git
    pkg-config
    rustPlatform.bindgenHook
  ]
  ++ lib.optional stdenv.hostPlatform.isLinux patchelf;

  buildInputs = [
    oniguruma
    openssl
    pdfium
    zstd
  ]
  ++ lib.optional enableOcr onnxruntime;

  postPatch = ''
    mkdir -p vendor/pdfium/lib vendor/onnx
    ln -s ${lib.getLib pdfium}/lib/libpdfium${sharedLib} vendor/pdfium/lib/libpdfium${sharedLib}
  ''
  + lib.optionalString enableOcr ''
    ln -s ${lib.getLib onnxruntime}/lib/libonnxruntime${sharedLib} vendor/onnx/libonnxruntime${sharedLib}
  '';

  preBuild = ''
    export DONSETCH_PDFIUM_DIR="$PWD/vendor/pdfium"
  '';

  postInstall =
    lib.optionalString enableOcr ''
      ln -s ${lib.getLib onnxruntime}/lib/libonnxruntime${sharedLib} $out/bin/libonnxruntime${sharedLib}
      rm -f $out/lib/libonnxruntime${sharedLib}
      rmdir --ignore-fail-on-non-empty $out/lib
    ''
    + lib.optionalString stdenv.hostPlatform.isLinux ''
      patchelf --add-rpath "${
        lib.makeLibraryPath [
          pdfium
          stdenv.cc.cc.lib
          oniguruma
          openssl
          zstd
        ]
      }" $out/bin/donsetch
    '';

  # Upstream's test suite requires network access and heavyweight OCR/V8 fixtures.
  doCheck = false;

  doInstallCheck = true;
  nativeInstallCheckInputs = [ versionCheckHook ];

  passthru.updateScript = _experimental-update-script-combinators.sequence [
    (nix-update-script { })
    ./update.sh
  ];

  env = {
    DONSETCH_PDFIUM_SHARED = "1";
    DONSETCH_PDFIUM_TAG = "nixpkgs-${pdfium.version}";
    RUSTY_V8_ARCHIVE = librusty-v8.archive;
    RUSTY_V8_SRC_BINDING_PATH = librusty-v8.bindings;
  };

  meta = {
    description = "Web fetch, search and crawl for AI agents";
    homepage = "https://github.com/dondai44423/donsetch";
    changelog = "https://github.com/dondai44423/donsetch/blob/v${finalAttrs.version}/CHANGELOG.md";
    license = lib.licenses.agpl3Only;
    maintainers = with lib.maintainers; [ lanovets ];
    mainProgram = "donsetch";
    # Keep in sync with PLATFORMS in update.sh.
    platforms = [
      "aarch64-darwin"
      "aarch64-linux"
      "x86_64-linux"
    ];
    sourceProvenance = with lib.sourceTypes; [
      fromSource
      binaryNativeCode
    ];
  };
})

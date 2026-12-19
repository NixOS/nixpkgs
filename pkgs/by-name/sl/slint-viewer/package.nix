{
  lib,
  stdenv,
  rustPlatform,
  fetchCrate,

  fontconfig,
  libGL,
  libx11,
  libxcursor,
  libxi,
  libxkbcommon,
  pkg-config,
  qt6,
  rust-jemalloc-sys,
  wayland,

  autoPatchelfHook,
  nix-update-script,
  versionCheckHook,
}:
rustPlatform.buildRustPackage (finalAttrs: {
  pname = "slint-viewer";
  version = "1.19.1";

  src = fetchCrate {
    inherit (finalAttrs) pname version;
    hash = "sha256-WZAobGHRg3GV5QWSRdIj6pLfmd20ZhLZ2FJn4gcslLg=";
  };

  cargoHash = "sha256-FJjbSHQzLKHR2Hy59ZZjPkb/46xk/5kCob2oYLP2NaY=";

  buildInputs = [
    qt6.qtbase
    qt6.qtsvg
    fontconfig
    libGL
    rust-jemalloc-sys
  ];

  buildFeatures = [ "gettext" ];

  nativeBuildInputs = [
    pkg-config
    qt6.wrapQtAppsHook
  ]
  ++ lib.optionals stdenv.hostPlatform.isLinux [ autoPatchelfHook ]
  ++ lib.optionals stdenv.hostPlatform.isDarwin [ rustPlatform.bindgenHook ];

  # stolen from the surfer package
  runtimeDependencies = lib.optionals stdenv.hostPlatform.isLinux [
    libGL
    libx11
    libxcursor
    libxi
    libxkbcommon
    wayland
  ];

  # There are no tests
  doCheck = false;
  doInstallCheck = true;
  nativeInstallCheckInputs = [ versionCheckHook ];

  passthru.updateScript = nix-update-script { };

  meta = {
    description = "Viewer for .slint files from the Slint Project";
    mainProgram = "slint-viewer";
    homepage = "https://crates.io/crates/slint-viewer";
    changelog = "https://github.com/slint-ui/slint/blob/master/CHANGELOG.md";
    license = lib.licenses.gpl3Only;
    platforms = lib.platforms.linux ++ lib.platforms.darwin;
    maintainers = with lib.maintainers; [ dtomvan ];
  };
})

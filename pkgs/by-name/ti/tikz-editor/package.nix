{
  lib,
  stdenv,
  fetchFromGitHub,
  rustPlatform,
  nodejs,
  npmHooks,
  fetchNpmDeps,
  cargo-tauri,
  pkg-config,
  wrapGAppsHook4,
  webkitgtk_4_1,
  apple-sdk_15,
  zenity,
  nix-update-script,
}:

rustPlatform.buildRustPackage (finalAttrs: {
  pname = "tikz-editor";
<<<<<<< HEAD
<<<<<<< HEAD
  version = "1.3.0";
=======
<<<<<<< HEAD
  version = "1.3.0";
=======
  version = "1.4.0";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
  version = "1.4.0";
=======
  version = "1.3.0";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
  __structuredAttrs = true;

  src = fetchFromGitHub {
    name = "${finalAttrs.pname}-${finalAttrs.version}-source";
    owner = "DominikPeters";
    repo = "tikz-editor";
    tag = "app-v${finalAttrs.version}";
<<<<<<< HEAD
<<<<<<< HEAD
=======
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
<<<<<<< HEAD
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
    hash = "sha256-Y9EGNvjh+3eGm7ynxC05QH1jfS3pipAjmP2Mnd/xMFs=";
  };

  cargoRoot = "apps/desktop/src-tauri";
  cargoHash = "sha256-lvxkEEMGJeo3wiIa94qp+A9JBuYDPwkKhsDn9p/yRy4=";
<<<<<<< HEAD
=======
=======
=======
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
    hash = "sha256-uvTSzSTgWqlMHsVGA+tFMqVGeqgk8+YT34yGIGq2iRk=";
  };

  cargoRoot = "apps/desktop/src-tauri";
  cargoHash = "sha256-YkYJPo9FpKhGxBsRiuCnqFqllI3f03Dc17IKCNWPPls=";
<<<<<<< HEAD
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
=======
    hash = "sha256-Y9EGNvjh+3eGm7ynxC05QH1jfS3pipAjmP2Mnd/xMFs=";
  };

  cargoRoot = "apps/desktop/src-tauri";
  cargoHash = "sha256-lvxkEEMGJeo3wiIa94qp+A9JBuYDPwkKhsDn9p/yRy4=";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)

  npmDeps = fetchNpmDeps {
    name = "${finalAttrs.pname}-${finalAttrs.version}-npm-deps";
    inherit (finalAttrs) src;
<<<<<<< HEAD
<<<<<<< HEAD
    hash = "sha256-ZlsxWDXYCvuvDi2Nr41eM4Z4UQ97V5QI8VHhPNIqCPI=";
=======
<<<<<<< HEAD
    hash = "sha256-ZlsxWDXYCvuvDi2Nr41eM4Z4UQ97V5QI8VHhPNIqCPI=";
=======
    hash = "sha256-Y/qwlBcPMzFesLHZIg455pGVqJBxoImxRYXfJzkaukc=";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
    hash = "sha256-Y/qwlBcPMzFesLHZIg455pGVqJBxoImxRYXfJzkaukc=";
=======
    hash = "sha256-ZlsxWDXYCvuvDi2Nr41eM4Z4UQ97V5QI8VHhPNIqCPI=";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
  };

  preBuild = ''
    patchShebangs --build apps/desktop/node_modules
    buildAndTestSubdir=$cargoRoot
  '';

  tauriBuildFlags = [ "--no-sign" ];

  nativeBuildInputs = [
    cargo-tauri.hook
    nodejs
    npmHooks.npmConfigHook
    pkg-config
  ]
  ++ lib.optionals stdenv.hostPlatform.isLinux [ wrapGAppsHook4 ];

  buildInputs =
    lib.optionals stdenv.hostPlatform.isLinux [
      webkitgtk_4_1
    ]
    # macOS 15 SDK: the Tauri/objc2 stack references AXPrefersNonBlinkingTextInsertionIndicator, a macOS 15 Accessibility symbol absent from the default SDK.
    ++ lib.optionals stdenv.hostPlatform.isDarwin [
      apple-sdk_15
    ];

  # tikz-editor shells out to zenity for message dialogs (e.g. the unsaved changes prompt)
  preFixup = lib.optionalString stdenv.hostPlatform.isLinux ''
    gappsWrapperArgs+=(--prefix PATH : ${lib.makeBinPath [ zenity ]})
  '';

  passthru.updateScript = nix-update-script { };

  meta = {
    description = "WYSIWYG editor for TikZ diagrams in LaTeX";
    homepage = "https://tikz.dev/editor/";
    changelog = "https://github.com/DominikPeters/tikz-editor/releases/tag/${finalAttrs.src.tag}";
    license = lib.licenses.mit;
    maintainers = [ lib.maintainers.haansn08 ];
    mainProgram = "tikz-editor";
    platforms = lib.platforms.all;
  };
})

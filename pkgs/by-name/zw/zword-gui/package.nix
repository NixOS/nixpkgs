{
  lib,
  stdenv,
  rustPlatform,
  fetchFromGitHub,
  copyDesktopItems,
  coreutils,
  desktopToDarwinBundle,
  makeBinaryWrapper,
  makeDesktopItem,
  pkg-config,
  fontconfig,
  libGL,
  libx11,
  libxcursor,
  libxi,
  libxkbcommon,
  libxrandr,
  wayland,
  writableTmpDirAsHomeHook,
  zword,
  nix-update-script,
}:

rustPlatform.buildRustPackage (finalAttrs: {
  pname = "zword-gui";
  __structuredAttrs = true;
  strictDeps = true;

  inherit (zword) src version;

  cargoRoot = "gui";
  buildAndTestSubdir = finalAttrs.cargoRoot;

  cargoHash = "sha256-hFq+e/hAckBTs5i6C2BqcHKOGFnJIYxxIjg5chU00C8=";

  postPatch = ''
    substituteInPlace gui/src/mcp/client.rs \
      --replace-fail '"/bin/sleep"' '"${lib.getExe' coreutils "sleep"}"' \
      --replace-fail '"/bin/cat"' '"${lib.getExe' coreutils "cat"}"' \
      --replace-fail '"/usr/bin/true"' '"${lib.getExe' coreutils "true"}"'
    substituteInPlace gui/src/views/settings.rs \
      --replace-fail '"/bin/ls"' '"/bin/sh"'
  '';

  nativeCheckInputs = [
    writableTmpDirAsHomeHook
  ];

  nativeBuildInputs = [
    copyDesktopItems
    makeBinaryWrapper
    pkg-config
  ]
  ++ lib.optionals stdenv.hostPlatform.isDarwin [ desktopToDarwinBundle ];

  buildInputs = lib.optionals stdenv.hostPlatform.isLinux [
    fontconfig
  ];

  postInstall = ''
    install -Dm444 gui/assets/zword-window.png $out/share/icons/hicolor/256x256/apps/zword-gui.png
  '';

  postFixup =
    lib.optionalString stdenv.hostPlatform.isLinux ''
      patchelf --add-rpath "${
        lib.makeLibraryPath [
          fontconfig
          libGL
          libx11
          libxcursor
          libxi
          libxkbcommon
          libxrandr
          wayland
        ]
      }" "$out/bin/zword-gui"
    ''
    + ''
      wrapProgram "$out/bin/zword-gui" \
        --prefix PATH : "${lib.makeBinPath [ zword ]}"
    '';

  desktopItems = [
    (makeDesktopItem {
      name = "zword-gui";
      exec = "zword-gui %F";
      icon = "zword-gui";
      desktopName = "Zword";
      genericName = "Reverse Engineering Client";
      comment = finalAttrs.meta.description;
      categories = [
        "Development"
        "Debugger"
      ];
      startupWMClass = "zword-gui";
    })
  ];

  passthru.updateScript = nix-update-script { };

  meta = {
    description = "Desktop client for the Zword reverse engineering engine";
    homepage = "https://github.com/sai2fast/zword";
    changelog = "https://github.com/sai2fast/zword/blob/${finalAttrs.src.tag}/CHANGELOG.md";
    license =
      with lib.licenses;
      AND [
        asl20
        ofl
      ];
    maintainers = with lib.maintainers; [ drupol ];
    mainProgram = "zword-gui";
    mainDarwinApp = "Zword.app";
    platforms = lib.platforms.linux ++ lib.platforms.darwin;
  };
})

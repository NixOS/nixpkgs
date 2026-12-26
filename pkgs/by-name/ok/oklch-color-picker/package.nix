{
  lib,
  nix-update-script,
  rustPlatform,
  fetchFromGitHub,
  versionCheckHook,
  autoPatchelfHook,
  wayland,
  libxkbcommon,
  libx11,
  libxcursor,
  libxi,
  libxrandr,
  libxcb,
  libGL,
  stdenv,
  makeDesktopItem,
  copyDesktopItems,
}:

rustPlatform.buildRustPackage (finalAttrs: {
  pname = "oklch-color-picker";
  version = "2.4.4";

  src = fetchFromGitHub {
    owner = "eero-lehtinen";
    repo = "oklch-color-picker";
    tag = finalAttrs.version;
    hash = "sha256-ty1zv6E9vBnG2QedbdZQcEcOPwKFCUlGCYXFxrTK/bY=";
  };

  cargoHash = "sha256-A8fu+hqA+sTuyqLXZI97RKLZciRAnjA8/WwPBDKune0=";

  nativeBuildInputs = [
    copyDesktopItems
  ]
  ++ lib.optionals stdenv.hostPlatform.isLinux [ autoPatchelfHook ];

  runtimeDependencies = [
    libGL
  ]
  ++ lib.optionals stdenv.hostPlatform.isLinux [
    wayland
    libxkbcommon
    libx11
    libxcursor
    libxi
    libxrandr
    libxcb
  ];

  nativeInstallCheckInputs = [ versionCheckHook ];
  doInstallCheck = true;
  passthru.updateScript = nix-update-script { };

  postInstall = ''
    install -Dm444 assets/icon.png $out/share/icons/hicolor/512x512/apps/${finalAttrs.meta.mainProgram}.png
  '';

  desktopItems = [
    (makeDesktopItem {
      name = finalAttrs.meta.mainProgram;
      exec = finalAttrs.meta.mainProgram;
      icon = finalAttrs.meta.mainProgram;
      desktopName = "OKLCH Color Picker";
      genericName = "Color Picker";
      comment = finalAttrs.meta.description;
      categories = [
        "Graphics"
      ];
    })
  ];

  meta = {
    description = "Color picker for Oklch";
    longDescription = ''
      A standalone color picker application using the Oklch
      colorspace (based on Oklab)
    '';
    homepage = "https://github.com/eero-lehtinen/oklch-color-picker";
    changelog = "https://github.com/eero-lehtinen/oklch-color-picker/releases/tag/${finalAttrs.version}";
    mainProgram = "oklch-color-picker";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [ videl ];
  };
})

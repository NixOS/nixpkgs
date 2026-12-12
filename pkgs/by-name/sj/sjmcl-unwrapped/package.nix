{
  lib,
  stdenv,
  cargo-tauri,
  fetchFromGitHub,
  nix-update-script,
  nodejs,
  pnpm,
  pnpmConfigHook,
  fetchPnpmDeps,
  pkg-config,
  rustPlatform,
  webkitgtk_4_1,
  wrapGAppsHook4,
  glib-networking,
  sqlite,
}:

rustPlatform.buildRustPackage (finalAttrs: {
  pname = "sjmcl-unwrapped";
  version = "1.5.0";

  __structuredAttrs = true;

  src = fetchFromGitHub {
    owner = "UNIkeEN";
    repo = "SJMCL";
    tag = "v${finalAttrs.version}";
    hash = "sha256-kfuhbe7LZfuqZvUFoVJ34KjXdxNFkDmjAdRgIndp4io=";
  };

  cargoHash = "sha256-JNKvVP4LEtCetUFfnDyDMHvku30h5SSMSP8xj42LOFk=";
  cargoRoot = "src-tauri";
  buildAndTestSubdir = finalAttrs.cargoRoot;

  cargoTestFlags = [
    # unit tests only exist in workspace member crates
    "--workspace"
    # skip doctests (doc examples are not compilable code)
    "--lib"
    "--bins"
    "--tests"
  ];

  pnpmDeps = fetchPnpmDeps {
    inherit (finalAttrs) pname version src;
    inherit pnpm;
    fetcherVersion = 5;
    hash = "sha256-lxl0fagv3YxgwFMrlngvf4n3202yFI6S0kpC9XaL1RA=";
  };

  nativeBuildInputs = [
    pnpm
    pnpmConfigHook
    nodejs

    cargo-tauri.hook
    wrapGAppsHook4

    pkg-config
  ];

  buildInputs = [
    sqlite
  ]
  ++ lib.optionals stdenv.hostPlatform.isLinux [
    glib-networking
    webkitgtk_4_1
  ];

  passthru.updateScript = nix-update-script { };

  meta = {
    description = "Open source Minecraft launcher designed by SJTU Minecraft Club";
    homepage = "https://mc.sjtu.cn/sjmcl";
    changelog = "https://github.com/UNIkeEN/SJMCL/releases/tag/${finalAttrs.src.tag}";
    license = lib.licenses.gpl3Only;
    maintainers = with lib.maintainers; [ frdrckii ];
    mainProgram = "SJMCL";
    platforms = lib.platforms.linux ++ lib.platforms.darwin;
  };
})

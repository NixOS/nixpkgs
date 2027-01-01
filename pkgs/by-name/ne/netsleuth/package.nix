{
  lib,
  stdenv,
  fetchFromGitHub,
  meson,
  ninja,
  pkg-config,
  appstream,
  blueprint-compiler,
  desktop-file-utils,
  python3,
  rustPlatform,
  rustc,
  cargo,
  wrapGAppsHook4,
  libadwaita,
  nix-update-script,
}:
stdenv.mkDerivation (finalAttrs: {
  pname = "netsleuth";
  version = "1.2.0";

  src = fetchFromGitHub {
    owner = "vmkspv";
    repo = "netsleuth";
    tag = "v${finalAttrs.version}";
    hash = "sha256-6qnNdmbmaCjan1pZspftsZDMdb+7u+BjRBW78CmRzzE=";
  };

  cargoDeps = rustPlatform.fetchCargoVendor {
    inherit (finalAttrs) pname version src;
    hash = "sha256-DtXya1fJwyPTeOgCHqTUE4sDIjNkOZSogd2GbVK2yjU=";
  };

  strictDeps = true;

  nativeBuildInputs = [
    meson
    ninja
    pkg-config
    appstream
    blueprint-compiler
    desktop-file-utils
    (python3.withPackages (ps: [ ps.pygobject3 ]))
    rustPlatform.cargoSetupHook
    rustc
    cargo
    wrapGAppsHook4
  ];

  buildInputs = [
    libadwaita
  ];

  passthru.updateScript = nix-update-script { };

  __structuredAttrs = true;

  meta = {
    description = "Simple utility for the calculation and analysis of IP subnet values";
    homepage = "https://github.com/vmkspv/netsleuth";
    changelog = "https://github.com/vmkspv/netsleuth/releases/tag/${finalAttrs.src.tag}";
    license = lib.licenses.gpl3Plus;
    maintainers = with lib.maintainers; [ Cameo007 ];
    mainProgram = "netsleuth";
    platforms = lib.platforms.linux;
  };
})

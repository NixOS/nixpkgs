{
  lib,
  rustPlatform,
  fetchFromGitHub,
  pkg-config,
  zstd,
  aws-lc,
  cmake,
  nix-update-script,
}:

rustPlatform.buildRustPackage (finalAttrs: {
  pname = "maki";
  version = "0.8.3";
  __structuredAttrs = true;

  src = fetchFromGitHub {
    owner = "tontinton";
    repo = "maki";
    tag = "v${finalAttrs.version}";
    hash = "sha256-XdIMnGp9QJDPXyKjzxdaKPBIJCWmj2P90MdvjM02knE=";
  };

  cargoHash = "sha256-KBgRS70sL0gACnl8+7+D2+AEVdVbnS9hWTFBWbvl6wQ=";

  nativeBuildInputs = [
    pkg-config
    cmake
  ];

  dontUseCmakeConfigure = true;

  buildInputs = [
    zstd
    aws-lc
  ];

  env.MAKI_DISABLE_UPDATE = "1";

  useNextest = true;

  passthru.updateScript = nix-update-script { };

  meta = {
    description = "An efficient AI coding agent extendable by neovim-like Lua plugins";
    homepage = "https://github.com/tontinton/maki";
    changelog = "https://github.com/tontinton/maki/releases/tag/${finalAttrs.src.tag}";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [
      iv-nn
      kpbaks
    ];
    mainProgram = "maki";
  };
})

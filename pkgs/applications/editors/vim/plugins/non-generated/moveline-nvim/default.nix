{
  lib,
  fetchFromGitHub,
  rustPlatform,
  vimUtils,
  stdenv,
  nix-update-script,
}:
let
  version = "0.3.1-unstable-2023-07-06";
  src = fetchFromGitHub {
    owner = "willothy";
    repo = "moveline.nvim";
    rev = "570603637be8af20e97b91cf554fef29cab73ca6";
    hash = "sha256-hq/n48JC1EgJbmb6b/1jQ8MNhbcsJD3wIYaKE1UiU30=";
  };
  moveline-lib = rustPlatform.buildRustPackage (finalAttrs: {
    inherit src version;
    pname = "moveline-lib";

    # Upstream doesn't contain a cargo lock
    cargoLock = {
      lockFile = ./Cargo.lock;
    };

    postPatch = ''
      ln -s ${finalAttrs.cargoDeps.lockFile} Cargo.lock
    ''
    # Fix never type fallback with recent Rust compilers:
    # https://github.com/mlua-rs/mlua/commit/884a025b521e4b110a6bd733c65a658c5a9e43d2
    + ''
      substituteInPlace "$cargoDepsCopy/mlua-0.8.10/src/chunk.rs" \
        --replace-fail \
          "self.call(())?;" \
          "self.call::<_, ()>(())?;"
    '';

    env.RUSTFLAGS = lib.optionalString stdenv.hostPlatform.isDarwin "-C link-arg=-undefined -C link-arg=dynamic_lookup";
  });
in
vimUtils.buildVimPlugin {
  inherit src version;
  pname = "moveline-nvim";

  preInstall =
    # https://github.com/neovim/neovim/issues/21749
    # Need to still copy generated library as `so` because neovim doesn't check for `dylib`
    let
      ext = stdenv.hostPlatform.extensions.sharedLibrary;
    in
    ''
      mkdir -p lua
      ln -s ${moveline-lib}/lib/libmoveline${ext} lua/moveline.so
    '';

  # Plugin generates a non lua file output that needs to be manually required
  nvimRequireCheck = "moveline";

  passthru = {
    updateScript = nix-update-script {
      extraArgs = [
        "--version=branch"
        "--generate-lockfile"
      ];
      attrPath = "vimPlugins.moveline-nvim.moveline-lib";
    };

    # needed for the update script
    inherit moveline-lib;
  };

  meta = {
    description = "Neovim plugin for moving lines up and down";
    homepage = "https://github.com/willothy/moveline.nvim";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [ redxtech ];
  };
}

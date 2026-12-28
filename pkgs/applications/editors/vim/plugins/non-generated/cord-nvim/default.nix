{
  lib,
  fetchFromGitHub,
  fetchpatch,
  rustPlatform,
  versionCheckHook,
  nix-update-script,
  vimUtils,
}:
let
  version = "2.3.29";
  src = fetchFromGitHub {
    owner = "vyfor";
    repo = "cord.nvim";
    tag = "v${version}";
    hash = "sha256-zQNkfw3YrEvs9JMgC5UnVE09S/bCIRT+R1j4KaAA0Kc=";
  };
  cord-server = rustPlatform.buildRustPackage {
    pname = "cord";
    inherit src version;

    __structuredAttrs = true;

    # The version in .github/server-version.txt differs from the one in Cargo.toml
    postPatch = ''
      substituteInPlace .github/server-version.txt \
        --replace-fail "2.3.13" "${version}"
    '';

    patches = [
      # fix: build error because of From<ParseError> impl
      # https://github.com/vyfor/cord.nvim/pull/365
      # Remove on next release
      (fetchpatch {
        url = "https://github.com/vyfor/cord.nvim/commit/f76c0b5673ce4ef32bf8ca52974ae7f3a98b6948.patch";
        hash = "sha256-L0Fy1ZQ5i9CxlpkzCdYLd994RkMMA0vY/mzcMat6diU=";
      })
    ];

    cargoHash = "sha256-f2bYDfWFfOm2H4iy0FS4g3NFW7uTB5/1CE7AQSr5llM=";

    # cord depends on nightly features
    env.RUSTC_BOOTSTRAP = 1;

    nativeInstallCheckInputs = [
      versionCheckHook
    ];
    doInstallCheck = false;

    meta.mainProgram = "cord";
  };
in
vimUtils.buildVimPlugin {
  pname = "cord.nvim";
  inherit version src;

  # Patch the logic used to find the path to the cord server
  # This still lets the user set config.advanced.server.executable_path
  # https://github.com/vyfor/cord.nvim/blob/v2.2.3/lua/cord/server/fs/init.lua#L10-L15
  postPatch = ''
    substituteInPlace lua/cord/server/fs/init.lua \
      --replace-fail \
        "or M.get_data_path()" \
        "or '${cord-server}'"
  '';

  passthru = {
    updateScript = nix-update-script {
      attrPath = "vimPlugins.cord-nvim.cord-nvim-rust";
    };

    # needed for the update script
    inherit cord-server;
  };

  # The lua file `lua/cord/api/log/file.lua` requires
  # the ENV `CORD_LOG_FILE` to be set,
  # without the ENV requiring the file fails.
  nvimSkipModule = [ "cord.api.log.file" ];

  meta = {
    homepage = "https://github.com/vyfor/cord.nvim";
    license = lib.licenses.asl20;
    changelog = "https://github.com/vyfor/cord.nvim/releases/tag/v${version}";
    maintainers = with lib.maintainers; [
      GaetanLepage
      qacow37
    ];
  };
}

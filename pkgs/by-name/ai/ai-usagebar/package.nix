{
  lib,
  stdenv,
  rustPlatform,
  fetchFromGitHub,
  gnutar,
  jq,
  makeWrapper,
  nasm,
  nix-update-script,
  pkg-config,
  procps,
  runCommand,
  sqlite,
  versionCheckHook,
  xdg-utils,
}:

rustPlatform.buildRustPackage (finalAttrs: {
  pname = "ai-usagebar";
  version = "1.59.0";

  __structuredAttrs = true;

  src = fetchFromGitHub {
    owner = "akitaonrails";
    repo = "ai-usagebar";
    tag = "v${finalAttrs.version}";
    hash = "sha256-g3k/0mmsgBNwD0MotEWY43hxhEs0cunvo+jsYmAG4jc=";
  };

  cargoHash = "sha256-2CQzNBCkqC2m+DjeFuzdxycYfSTG127kvsf032OWT+s=";

  nativeBuildInputs = [
    makeWrapper
    pkg-config
  ]
  ++ lib.optionals stdenv.hostPlatform.isx86_64 [ nasm ];

  # cargoSetupHook disables libsqlite3-sys' bundled SQLite.
  buildInputs = [ sqlite ];

  postPatch = ''
    # The cross-platform Claude Desktop archive tests invoke tar directly.
    substituteInPlace src/claude_desktop/app.rs \
      --replace-fail '"/usr/bin/tar"' '"${lib.getExe gnutar}"'
  '';

  postInstall = ''
    # Without the optional Linux tray feature, this binary is only a stub.
    rm "$out/bin/ai-usagebar-tray"

    install -Dm644 config.example.toml "$out/share/ai-usagebar/config.example.toml"

    for program in ai-usagebar ai-usagebar-tui; do
      wrapProgram "$out/bin/$program" \
        --prefix PATH : "${
          lib.makeBinPath [
            procps
            xdg-utils
          ]
        }"
    done
  '';

  nativeInstallCheckInputs = [ versionCheckHook ];
  doInstallCheck = true;

  passthru = {
    updateScript = nix-update-script { };
    tests.smoke =
      runCommand "ai-usagebar-smoke-test"
        {
          nativeBuildInputs = [
            finalAttrs.finalPackage
            jq
          ];
        }
        ''
          export HOME="$TMPDIR/home"
          mkdir -p "$HOME"

          ai-usagebar --help > /dev/null
          ai-usagebar-tui --help > /dev/null
          ai-usagebar vendors --json | jq -e '.vendors | type == "array" and length > 0'
          touch "$out"
        '';
  };

  meta = {
    description = "CLI and TUI for tracking AI plan usage, with Waybar integration";
    homepage = "https://github.com/akitaonrails/ai-usagebar";
    changelog = "https://github.com/akitaonrails/ai-usagebar/releases/tag/v${finalAttrs.version}";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [ dyegoaurelio ];
    mainProgram = "ai-usagebar";
    platforms = lib.platforms.linux;
  };
})

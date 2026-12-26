{
  lib,
  buildGo127Module,
  fetchFromGitHub,
  stdenv,
  _experimental-update-script-combinators,
  versionCheckHook,
  nix-update-script,
  writeShellApplication,
  nix,
  gnugrep,
  gnused,
}:

let
  buildGoModule = buildGo127Module;
in
buildGoModule (finalAttrs: {
  pname = "typescript";
  version = "7.1.2";

  __structuredAttrs = true;

  src = fetchFromGitHub {
    owner = "microsoft";
    repo = "TypeScript";
    tag = "v${finalAttrs.version}";
    hash = "sha256-eDmXyLuA/30415aMy6TuY5Ibe4Qutivu0eZDBFXjRuQ=";
  };

  modRoot = "tsc";

  vendorHash = "sha256-uOK8ZM6oSDhUNXRIoz49zntm6r9A4PUjyNw3bJvYCoA=";

  tags = [
    # Prevent LSP issues. In embed mode, "Go to Definition" fails for built-in types:
    #   - https://github.com/microsoft/typescript-go/pull/4197
    #   - https://github.com/microsoft/typescript-go/pull/3840
    "noembed"
  ];

  ldflags = [
    "-s"
    "-w"
  ];

  env = {
    CGO_ENABLED = 0;
    GOWORK = "off";
  };

  subPackages = [
    "cmd/tsc"
  ];

  # When built with the "noembed" tag, the executable must be under "lib/${pname}/" to resolve its paths.
  postInstall = ''
    lib_dir="$out/lib/${finalAttrs.pname}"
    mkdir -p "$lib_dir"
    cp -r internal/bundled/libs/. "$lib_dir"

    mv "$out/bin/tsc" "$lib_dir/tsc"

    ln -s "$lib_dir/tsc" "$out/bin/tsc"
  '';

  checkFlags = lib.optionals stdenv.hostPlatform.isDarwin [
    # Fails in aarch64-darwin sandbox
    "-skip=^TestCommandLineTermination$"
  ];

  nativeInstallCheckInputs = [
    versionCheckHook
  ];
  doInstallCheck = true;

  passthru = {
    updateScript = _experimental-update-script-combinators.sequence [
      (nix-update-script {
        extraArgs = [
          "--use-github-releases"
          "--version-regex=^v(7\\.[\\d.]+)$"
          "--src-only"
        ];
      })

      (lib.getExe (writeShellApplication {
        name = "typescript-go-version-updater";
        runtimeInputs = [
          nix
          gnugrep
          gnused
        ];
        text = ''
          new_src="$(nix-build --attr 'pkgs.typescript_7.src' --no-out-link)"
          new_go_major_minor="$(grep --only-matching --perl-regexp '^go \K([0-9]+\.[0-9]+)' "$new_src/tsc/go.mod")"
          sed -i -E "s/buildGo[0-9]+Module/buildGo''${new_go_major_minor//./}Module/g" '${toString ./package.nix}'
        '';
      }))

      # Update vendorHash
      (nix-update-script {
        extraArgs = [ "--version=skip" ];
      })
    ];
  };

  meta = {
    description = "Superset of JavaScript that compiles to clean JavaScript output";
    homepage = "https://www.typescriptlang.org/";
    changelog = "https://github.com/microsoft/TypeScript/releases/tag/v${finalAttrs.version}";
    license = lib.licenses.asl20;
    maintainers = with lib.maintainers; [
      kachick
    ];
    mainProgram = "tsc";
  };
})

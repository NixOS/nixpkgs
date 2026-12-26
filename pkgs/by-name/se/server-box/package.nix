{
  lib,
  flutter350,
  fetchFromGitHub,
  autoPatchelfHook,
  copyDesktopItems,
  makeDesktopItem,
  runCommand,
  yq,
  yq-go,
  _experimental-update-script-combinators,
  nix-update-script,
  dart,
  libayatana-appindicator,
  rustPlatform,
  rustc,
  cargo,
  writeShellScriptBin,
  pkg-config,
  gtk3,
  libx11,
  libxi,
}:

let
  version = "1.0.2072";

  src = fetchFromGitHub {
    owner = "lollipopkit";
    repo = "flutter_server_box";
    tag = "v${version}";
    fetchSubmodules = true;
    hash = "sha256-1v9VP3L+TsbqzixB6Tf0hKbfA2IvzIazBEL6kNGdAME=";
  };

  # Native asset hooks preserve NIX_* variables, but filter out PKG_CONFIG_PATH.
  pkgConfigShim = writeShellScriptBin "pkg-config" ''
    export PKG_CONFIG_PATH="$NIX_SERVER_BOX_PKG_CONFIG_PATH"
    exec ${lib.getExe pkg-config} "$@"
  '';

  # so hook/build.dart call cargo from nixpkgs
  rustupShim = writeShellScriptBin "rustup" ''
    case "''${1-}" in
      show)
        echo "${rustc.version} (default)"
        ;;
      run)
        # `rustup run <toolchain> cargo ...` becomes `cargo ...`.
        shift 2
        exec "$@"
        ;;
      *)
        echo "rustup shim: unsupported invocation: $*" >&2
        exit 1
        ;;
    esac
  '';
in
flutter350.buildFlutterApplication (finalAttrs: {
  pname = "server-box";
  inherit version src;

  pubspecLock = lib.importJSON ./pubspec.lock.json;

  gitHashes = lib.importJSON ./git-hashes.json;

  # Collect the crates used by all four native asset hooks. Each hook still
  # builds with its own upstream lockfile.
  cargoDeps = rustPlatform.fetchCargoVendor {
    inherit (finalAttrs) pname version src;
    nativeBuildInputs = [ yq ];
    postPatch = ''
      tomlq -t -s '{
        version: .[0].version,
        package: [.[].package[] | select(.source)] | unique_by(.name, .version, .source)
      }' Cargo.lock \
        packages/fl_lib/rust/Cargo.lock \
        packages/fl_pi_llm/fl_pi_llm/rust/Cargo.lock \
        ${finalAttrs.passthru.pubspecLock.dependencySources.rage}/rust/Cargo.lock > combined.lock
      mv combined.lock Cargo.lock
    '';
    hash = "sha256-UW+SeDNHzQ0LXGFsYMGkik+Wu5N/iB2rDt1QQxqcm+8=";
  };

  preBuild = ''
    export NIX_SERVER_BOX_PKG_CONFIG_PATH="$PKG_CONFIG_PATH"
    export PATH="${lib.getBin pkgConfigShim}/bin:$PATH"
    export CARGO_BUILD_JOBS="$NIX_BUILD_CORES"

    # Hooks run in different source directories but share Cargo's home.
    mkdir -p "$HOME/.cargo"
    substitute "$cargoDeps/.cargo/config.toml" "$HOME/.cargo/config.toml" \
      --subst-var-by vendor "$cargoDeps"
    printf '\n[net]\noffline = true\n' >> "$HOME/.cargo/config.toml"
  '';

  nativeBuildInputs = [
    copyDesktopItems
    autoPatchelfHook
    cargo
    rustc
    rustupShim
  ];

  buildInputs = [
    libayatana-appindicator
    gtk3
    libx11
    libxi
  ];

  desktopItems = [
    (makeDesktopItem {
      name = "server-box";
      exec = "ServerBox";
      icon = "server-box";
      genericName = "ServerBox";
      desktopName = "ServerBox";
      categories = [ "Utility" ];
      keywords = [
        "server"
        "ssh"
        "sftp"
        "system"
      ];
    })
  ];

  extraWrapProgramArgs = [
    "--prefix"
    "LD_LIBRARY_PATH"
    ":"
    "${placeholder "out"}/app/server-box/lib"
  ];

  postInstall = ''
    install -D --mode=0644 assets/app_icon.png $out/share/icons/hicolor/512x512/apps/server-box.png
  '';

  passthru = {
    pubspecSource =
      runCommand "pubspec.lock.json"
        {
          inherit src;
          nativeBuildInputs = [ yq-go ];
        }
        ''
          yq eval --output-format=json --prettyPrint $src/pubspec.lock > "$out"
        '';
    updateScript = _experimental-update-script-combinators.sequence [
      (nix-update-script { extraArgs = [ "--src-only" ]; })
      (
        (_experimental-update-script-combinators.copyAttrOutputToFile "server-box.pubspecSource" ./pubspec.lock.json)
        // {
          supportedFeatures = [ ];
        }
      )
      {
        command = [
          dart.fetchGitHashesScript
          "--input"
          ./pubspec.lock.json
          "--output"
          ./git-hashes.json
        ];
        supportedFeatures = [ ];
      }
      # The Cargo hash also depends on the version of rage in pubspec.lock.
      (nix-update-script {
        extraArgs = [
          "--version=skip"
          "--no-src"
        ];
      })
    ];
  };

  meta = {
    description = "Server status & toolbox";
    homepage = "https://serverbox.lollipopkit.com";
    downloadPage = "https://serverbox.lollipopkit.com/docs/installation/";
    changelog = "https://github.com/lollipopkit/flutter_server_box/releases/tag/${src.tag}";
    mainProgram = "ServerBox";
    license = lib.licenses.agpl3Only;
    platforms = lib.platforms.linux;
    maintainers = with lib.maintainers; [ ulysseszhan ];
  };
})

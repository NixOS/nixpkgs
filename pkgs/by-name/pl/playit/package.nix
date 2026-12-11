{
  lib,
  fetchFromGitHub,
  rustPlatform,
  versionCheckHook,
  cacert,
  copyDesktopItems,
  libxcb,
  libxkbcommon,
  vulkan-loader,
  wayland,
  nixosTests,
  nix-update-script,
}:

rustPlatform.buildRustPackage (finalAttrs: {
  pname = "playit";
<<<<<<< HEAD
<<<<<<< HEAD
  version = "2.1.0";
=======
<<<<<<< HEAD
  version = "2.1.0";
=======
  version = "2.1.1";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
  version = "2.1.1";
=======
  version = "2.1.0";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)

  src = fetchFromGitHub {
    owner = "playit-cloud";
    repo = "playit-agent";
    tag = "v${finalAttrs.version}";
<<<<<<< HEAD
<<<<<<< HEAD
=======
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
<<<<<<< HEAD
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
    hash = "sha256-6MOeXcgpbu72e9Banx/uPAXame9Vv4UA5S19Nq0Zaj8=";
  };

  cargoHash = "sha256-OYRF9ManXidmV3qntz0I3zTHb3W2obwLSydZ5MlytEU=";
<<<<<<< HEAD
=======
=======
=======
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
    hash = "sha256-IJBhkfHnlexNTPwFeEhan989B4Ft34QLvxiAGyvEf54=";
  };

  cargoHash = "sha256-NP0nsTq2QBV0wuPSrLdnTNyzo+mdJGdIPq1cFPMsENY=";
<<<<<<< HEAD
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
=======
    hash = "sha256-6MOeXcgpbu72e9Banx/uPAXame9Vv4UA5S19Nq0Zaj8=";
  };

  cargoHash = "sha256-OYRF9ManXidmV3qntz0I3zTHb3W2obwLSydZ5MlytEU=";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)

  cargoBuildFlags = [
    "--workspace"
    "--exclude"
    "playitd-tray" # Only works on Windows and macOS
  ];

  __structuredAttrs = true;

  nativeBuildInputs = [
    copyDesktopItems
  ];

  buildInputs = [
    libxcb
    libxkbcommon
  ];

  postFixup = ''
    patchelf $out/bin/playit-gui --add-rpath ${
      lib.makeLibraryPath [
        vulkan-loader
        wayland
      ]
    }
  '';

  doCheck = true;
  doInstallCheck = true;

  checkFlags = [
    # Requires a routable outgoing IPv4 address
    "--skip=network::udp::udp_clients::tests::each_flow_keeps_the_outgoing_address_that_was_current_when_it_opened"
    "--skip=nethernet_with_signaling_"
  ];

  nativeCheckInputs = [
    cacert
    versionCheckHook
  ];

  versionCheckProgramArg = "version";

  preCheck = ''
    # nixpkgs strips the binaries itself; the manifest's strip setting makes
    # the build and check phases disagree, which causes a rebuild during the check phase.
    export CARGO_PROFILE_RELEASE_STRIP=false
  '';

  desktopItems = [ "linux/gg.playit.gui.desktop" ];
  postInstall = ''
    for size in 32 48 64 128; do
      install -Dm644 "linux/icons/gg.playit.gui-$size.png" \
        "$out/share/icons/hicolor/''${size}x''${size}/apps/gg.playit.gui.png"
    done
  '';

  passthru = {
<<<<<<< HEAD
<<<<<<< HEAD
    updateScript = nix-update-script { };
=======
<<<<<<< HEAD
    updateScript = nix-update-script { };
=======
    updateScript = nix-update-script {
      extraArgs = [ "--version-regex=^v(\\d+\\.\\d+\\.\\d+)$" ];
    };
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
    updateScript = nix-update-script {
      extraArgs = [ "--version-regex=^v(\\d+\\.\\d+\\.\\d+)$" ];
    };
=======
    updateScript = nix-update-script { };
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)

    tests = {
      inherit (nixosTests) playit;
    };
  };

  meta = {
    mainProgram = "playit-cli";
    description = "Tool to expose game servers running on a local machine to the internet";
    homepage = "https://github.com/playit-cloud/playit-agent";
    changelog = "https://github.com/playit-cloud/playit-agent/releases/tag/${finalAttrs.src.tag}";
    license = lib.licenses.bsd2;
    maintainers = with lib.maintainers; [ pedorich-n ];
    platforms = lib.platforms.linux;
  };
})

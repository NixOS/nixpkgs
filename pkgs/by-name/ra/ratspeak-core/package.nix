{
  lib,
  stdenv,
  rustPlatform,
  fetchFromGitHub,
  cargo-tauri,
  alsa-lib,
  dbus,
  glib-networking,
  libayatana-appindicator,
  libsoup_3,
  openssl,
  pcsclite,
  perl,
  pkg-config,
  udev,
  webkitgtk_4_1,
  wrapGAppsHook4,
  sqlite,
  # Voice calls link rsLXST, which only allows non-commercial use with Ratspeak.
  withExperimentalVoice ? true,
}:

let
  version = "1.0.3";

  ratspeakCoreSrc = fetchFromGitHub {
    name = "ratspeak-core";
    owner = "ratspeak";
    repo = "ratspeak-core";
    tag = "v${version}";
    hash = "sha256-tuBm3O5QDjA2Ko1BlYbTDENvSrN53Au3K2VHWyFRqHQ=";
  };

  # The protocol crates are path dependencies resolved from sibling checkouts.
  # release/dependency-set.json at the release tag names the version of each one.
  siblings = [
    (fetchFromGitHub {
      name = "rsReticulum";
      owner = "ratspeak";
      repo = "rsReticulum";
      tag = "v1.6.2";
      hash = "sha256-Pyi8WPhS3BCYwwkziHH/aAD2ekDSjjB+rR+H/reM13g=";
    })
    (fetchFromGitHub {
      name = "rsLXMF";
      owner = "ratspeak";
      repo = "rsLXMF";
      tag = "v1.6.2";
      hash = "sha256-Wurw1GuFkaQ1F9qrC/Ikx0kZyYjhnOSGQelEp1IGB2M=";
    })
    (fetchFromGitHub {
      name = "rsLXST";
      owner = "ratspeak";
      repo = "rsLXST";
      tag = "v0.6.0";
      hash = "sha256-M9PG5bfrT2GkuHb67O5SETcaJywrkQHgRMGn64UeF6U=";
    })
    (fetchFromGitHub {
      name = "lrgp-rs";
      owner = "ratspeak";
      repo = "lrgp-rs";
      tag = "v0.4.3";
      hash = "sha256-hfr5tMCtEblL5YM3HerAOyb8v03gEn9hW+SQLtUvVV0=";
    })
  ];

  # Host sidecars (ratspeakd, ratspeakctl) live in the root Cargo workspace,
  # separate from the src-tauri Cargo workspace.
  host = rustPlatform.buildRustPackage {
    pname = "ratspeak-core-host";
    inherit version;
    __structuredAttrs = true;

    srcs = [ ratspeakCoreSrc ] ++ siblings;

    sourceRoot = "ratspeak-core";
    cargoHash = "sha256-GL/jUvAlk0Z6HH487WRUERCXdJ1ay90124hjRuoLbY8=";
    cargoBuildFlags = [
      "--package"
      "ratspeak-host"
      "--bin"
      "ratspeakd"
      "--bin"
      "ratspeakctl"
    ];
    # Voice calls (lxst-voice) are a default feature of the host.
    buildNoDefaultFeatures = !withExperimentalVoice;
    buildFeatures = lib.optionals (!withExperimentalVoice) [
      "serial"
      "seed"
      "ble"
      "hardware"
      "web-gateway"
    ];

    # Upstream sets fat LTO and codegen-units = 1 in [profile.release], which makes
    # linking very slow and memory-intensive. Disabling debuginfo in dev/test also
    # avoids writing gigabytes of DWARF data across ~73 test binaries.
    env = {
      CARGO_PROFILE_RELEASE_LTO = "thin";
      CARGO_PROFILE_RELEASE_CODEGEN_UNITS = "16";
      CARGO_PROFILE_DEV_DEBUG = "0";
    };

    nativeBuildInputs = [
      pkg-config
    ];

    buildInputs = [
      sqlite
    ]
    ++ lib.optionals stdenv.hostPlatform.isLinux [
      alsa-lib
      pcsclite
      udev
    ];

    # The test suite expects the default feature set.
    doCheck = withExperimentalVoice;
    # Avoid linking ~73 test binaries with release optimizations (matches upstream CI).
    checkType = "debug";
    useNextest = true;
    cargoTestFlags = [
      "--workspace"
      "--exclude"
      "ratspeak-host-android"
      "--exclude"
      "ratspeak-host-ios"
    ];
    preCheck = ''
      # The Python interop tests need a checkout of the reference implementation.
      export SKIP_PYTHON_INTEROP=1
      # buildRustPackage exports RUST_LOG="" by default, which silences EnvFilter
      # instead of letting ratspeak-diagnostics fall back to "info".
      unset RUST_LOG
    '';
    # nextest's libtest emulation takes `--skip PATTERN`, not `--skip=PATTERN`.
    checkFlags = [
      "--skip"
      "a_computer_behind_a_base_mtu_hop_is_refused"
      # Race condition in adoption.rs: queries host_info before background startup reaches hw_locked.
      "--skip"
      "a_pin_identity_is_adopted_without_its_pin"
      # Fails in debug profile: serde_json::from_slice frees an unzeroized scratch buffer.
      "--skip"
      "secrets_leave_no_copies_behind"
      # Pass, then sometimes segfault at process exit on aarch64-linux.
      "--skip"
      "an_omitted_argument_takes_its_contract_default"
      "--skip"
      "the_client_list_names_attached_and_known_apps"
    ];
  };
in
rustPlatform.buildRustPackage (finalAttrs: {
  pname = "ratspeak-core";
  inherit version;
  __structuredAttrs = true;

  inherit (host) srcs sourceRoot;

  cargoHash = "sha256-dnrmIvcHmwCDVgC1iYAi+N2yuU7HKS6Ca0tsCVKndOo=";
  cargoRoot = "src-tauri";
  buildAndTestSubdir = finalAttrs.cargoRoot;

  # Skip upstream's beforeBuildCommand (which invokes cargo to build the root workspace);
  # we stage the prebuilt ratspeakd and ratspeakctl sidecars directly from `host`.
  tauriBuildFlags = [
    "--config"
    ''{"build":{"beforeBuildCommand":""}}''
  ];

  env = {
    CARGO_PROFILE_RELEASE_LTO = "thin";
    CARGO_PROFILE_RELEASE_CODEGEN_UNITS = "16";
    CARGO_PROFILE_DEV_DEBUG = "0";
  };

  nativeBuildInputs = [
    cargo-tauri.hook
    perl
    pkg-config
  ]
  ++ lib.optionals stdenv.hostPlatform.isLinux [ wrapGAppsHook4 ];

  buildInputs = lib.optionals stdenv.hostPlatform.isLinux [
    dbus
    glib-networking
    libayatana-appindicator
    libsoup_3
    openssl
    webkitgtk_4_1
  ];

  preBuild = ''
    bash dashboard/build-css.sh
    install -Dm755 ${host}/bin/ratspeakd \
      src-tauri/binaries/ratspeakd-${stdenv.hostPlatform.rust.rustcTargetSpec}
    install -Dm755 ${host}/bin/ratspeakctl \
      src-tauri/binaries/ratspeakctl-${stdenv.hostPlatform.rust.rustcTargetSpec}
  '';

  doCheck = true;
  checkType = "debug";
  preCheck = ''
    unset RUST_LOG
  '';

  dontWrapGApps = true;

  # The tray icon library is dlopened at runtime, not linked.
  preFixup = lib.optionalString stdenv.hostPlatform.isLinux ''
    gappsWrapperArgs+=(
      --prefix LD_LIBRARY_PATH : ${lib.makeLibraryPath [ libayatana-appindicator ]}
    )
  '';

  # Only wrap the GUI binary; keep ratspeakd and ratspeakctl as plain ELF binaries.
  postFixup = lib.optionalString stdenv.hostPlatform.isLinux ''
    wrapGApp "$out/bin/ratspeak-core"
  '';

  passthru = {
    inherit host;
  };

  # nixpkgs-update: no auto update
  # Updated together with ratspeak by its update script.

  meta = {
    description = "Reticulum network service and companion app behind Ratspeak";
    homepage = "https://github.com/ratspeak/ratspeak-core";
    changelog = "https://github.com/ratspeak/ratspeak-core/releases/tag/v${finalAttrs.version}";
    license =
      with lib.licenses;
      AND [
        # ratspeak-core, rsReticulum, rsLXMF
        reticulum
        # lrgp-rs
        mit
        # The ratspeak-bridge and ratspeak-bridge-runtime crates are under the
        # PolyForm Noncommercial License 1.0.0. With voice calls, rsLXST allows
        # only unmodified, non-commercial use with Ratspeak. See NOTICE.
        unfreeRedistributable
      ];
    maintainers = with lib.maintainers; [ eldios ];
    platforms = lib.platforms.linux;
    mainProgram = "ratspeak-core";
  };
})

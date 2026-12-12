{
  lib,
  stdenv,
  fetchFromGitHub,
  rustPlatform,
  cosmic-theme-bundles,
  libcosmicAppHook,
  just,
  nasm,
  dav1d,
  nix-update-script,
  nixosTests,
}:

rustPlatform.buildRustPackage (finalAttrs: {
  pname = "cosmic-bg";
  version = "1.12.0";

  # nixpkgs-update: no auto update
  src = fetchFromGitHub {
    owner = "pop-os";
    repo = "cosmic-bg";
    tag = "epoch-${finalAttrs.version}";
    hash = "sha256-wWS77EfEmtYHHVaQq7VbZ2UxCvcySUb/Ud1RRExxIpA=";
  };

  postPatch = ''
    substituteInPlace config/src/lib.rs data/v1/all data/dark/v1/all \
      --replace-fail '/usr/share/backgrounds/cosmic/system76-cosmic-dark.png' \
      "${cosmic-theme-bundles}/share/backgrounds/cosmic/system76-cosmic-dark.png"
    substituteInPlace data/light/v1/all \
      --replace-fail '/usr/share/backgrounds/cosmic/system76-cosmic-light.png' \
      "${cosmic-theme-bundles}/share/backgrounds/cosmic/system76-cosmic-light.png"
  '';

  cargoHash = "sha256-ZMuBFfNzzj4Tr+MBxQ+mBU0VGi3NdJ+o2RlmW3yrGXo=";

  separateDebugInfo = true;
  __structuredAttrs = true;

  nativeBuildInputs = [
    just
    libcosmicAppHook
  ]
  ++ lib.optionals stdenv.hostPlatform.isx86 [
    nasm
  ];

  buildInputs = [
    dav1d
  ];

  dontUseJustBuild = true;
  dontUseJustCheck = true;

  justFlags = [
    "--set"
    "prefix"
    (placeholder "out")
    "--set"
    "cargo-target-dir"
    "target/${stdenv.hostPlatform.rust.cargoShortTarget}"
  ];

  passthru = {
    tests = {
      inherit (nixosTests)
        cosmic
        cosmic-autologin
        cosmic-noxwayland
        cosmic-autologin-noxwayland
        ;
    };

    updateScript = nix-update-script {
      extraArgs = [
        "--version-regex"
        "epoch-(.*)"
      ];
    };
  };

  meta = {
    homepage = "https://github.com/pop-os/cosmic-bg";
    description = "Applies Background for the COSMIC Desktop Environment";
    license = lib.licenses.mpl20;
    teams = [ lib.teams.cosmic ];
    upgradeGroup = lib.upgradeGroups.cosmic;
    platforms = lib.platforms.linux;
    mainProgram = "cosmic-bg";
  };
})

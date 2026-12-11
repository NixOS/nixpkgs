{
  lib,
  stdenv,
  fetchFromGitHub,
  rustPlatform,
<<<<<<< HEAD
<<<<<<< HEAD
=======
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
<<<<<<< HEAD
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
  cosmic-wallpapers,
  libcosmicAppHook,
  just,
  nasm,
<<<<<<< HEAD
=======
=======
  cosmic-theme-bundles,
  libcosmicAppHook,
  just,
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
  cosmic-theme-bundles,
  libcosmicAppHook,
  just,
=======
  cosmic-wallpapers,
  libcosmicAppHook,
  just,
  nasm,
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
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
<<<<<<< HEAD
<<<<<<< HEAD
    substituteInPlace config/src/lib.rs data/v1/all \
      --replace-fail '/usr/share/backgrounds/cosmic/system76-cosmic-dark.png' \
      "${cosmic-wallpapers}/share/backgrounds/cosmic/system76-cosmic-dark.png"
=======
<<<<<<< HEAD
<<<<<<< HEAD
    substituteInPlace config/src/lib.rs data/v1/all \
      --replace-fail '/usr/share/backgrounds/cosmic/system76-cosmic-dark.png' \
      "${cosmic-wallpapers}/share/backgrounds/cosmic/system76-cosmic-dark.png"
=======
=======
=======
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
    substituteInPlace config/src/lib.rs data/v1/all data/dark/v1/all \
      --replace-fail '/usr/share/backgrounds/cosmic/system76-cosmic-dark.png' \
      "${cosmic-theme-bundles}/share/backgrounds/cosmic/system76-cosmic-dark.png"
    substituteInPlace data/light/v1/all \
      --replace-fail '/usr/share/backgrounds/cosmic/system76-cosmic-light.png' \
      "${cosmic-theme-bundles}/share/backgrounds/cosmic/system76-cosmic-light.png"
<<<<<<< HEAD
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
=======
    substituteInPlace config/src/lib.rs data/v1/all \
      --replace-fail '/usr/share/backgrounds/cosmic/system76-cosmic-dark.png' \
      "${cosmic-wallpapers}/share/backgrounds/cosmic/system76-cosmic-dark.png"
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
  '';

  cargoHash = "sha256-ZMuBFfNzzj4Tr+MBxQ+mBU0VGi3NdJ+o2RlmW3yrGXo=";

  separateDebugInfo = true;
  __structuredAttrs = true;

  nativeBuildInputs = [
    just
    libcosmicAppHook
<<<<<<< HEAD
<<<<<<< HEAD
  ]
  ++ lib.optionals stdenv.hostPlatform.isx86 [
    nasm
=======
<<<<<<< HEAD
  ]
  ++ lib.optionals stdenv.hostPlatform.isx86 [
    nasm
=======
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
=======
  ]
  ++ lib.optionals stdenv.hostPlatform.isx86 [
    nasm
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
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
    platforms = lib.platforms.linux;
    mainProgram = "cosmic-bg";
  };
})

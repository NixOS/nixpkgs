{
  lib,
  stdenv,
  fetchFromGitHub,
  autoreconfHook,
  enableMail ? false,
  gnused,
  hostname,
  mailutils,
<<<<<<< HEAD
<<<<<<< HEAD
=======
<<<<<<< HEAD
=======
  bashNonInteractive,
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
  bashNonInteractive,
=======
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
  systemdLibs,
  writeShellScript,
  nix-update,
}:

let
  scriptPath = lib.makeBinPath (
    [
      gnused
      hostname
    ]
    ++ lib.optionals enableMail [ mailutils ]
  );

in
stdenv.mkDerivation (finalAttrs: {
  pname = "smartmontools";
  version = "7.5";

  src = fetchFromGitHub {
    owner = "smartmontools";
    repo = "smartmontools";
    tag = "RELEASE_${lib.replaceString "." "_" finalAttrs.version}";
    hash = "sha256-/2J73F97yiPlUnGkzewWzU+sARaeqgVc/3ScjVlHhQE=";
  };

  prePatch = ''
    cd smartmontools
  '';
  patches = [
    # fixes darwin build
    ./smartmontools.patch
  ];
  postPatch = ''
    ln -sf "$drivedb" drivedb.h
  '';

  configureFlags = [
    "--with-scriptpath=${scriptPath}"
    # does not work on NixOS
    "--without-update-smart-drivedb"
  ];

  outputs = [
    "out"
    "man"
    "doc"
  ];

  nativeBuildInputs = [ autoreconfHook ];
<<<<<<< HEAD
<<<<<<< HEAD
  buildInputs = lib.optionals (lib.meta.availableOn stdenv.hostPlatform systemdLibs) [ systemdLibs ];
=======
<<<<<<< HEAD
<<<<<<< HEAD
  buildInputs = lib.optionals (lib.meta.availableOn stdenv.hostPlatform systemdLibs) [ systemdLibs ];
=======
=======
=======
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
  buildInputs = [
    bashNonInteractive
  ]
  ++ lib.optionals (lib.meta.availableOn stdenv.hostPlatform systemdLibs) [
    systemdLibs
  ];

  strictDeps = true;
<<<<<<< HEAD
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
=======
  buildInputs = lib.optionals (lib.meta.availableOn stdenv.hostPlatform systemdLibs) [ systemdLibs ];
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
  enableParallelBuilding = true;

  drivedb = fetchFromGitHub {
    owner = "smartmontools";
    repo = "smartmontools";
    rev = "794fa5069ee298c82f93ff0a7f7ef6a5fdd10e5e";
    hash = "sha256-WBed5elI+WsIiIJ1YVkdVGJ4XMrGRFIFWqk6ffVl0bU=";
    postFetch = ''
      mv "$out/smartmontools/drivedb.h" "$TMPDIR/drivedb.h"
      rm -rf "$out"
      mv "$TMPDIR/drivedb.h" "$out"
    '';
    passthru = {
      # Necessary so that nix-update can update the drivedb
      src = finalAttrs.drivedb;
      pname = "smartmontools-drivedb";
      version = "${finalAttrs.version}-drivedb-unstable";
    };
  };

  passthru.updateScript = writeShellScript "update-smartmontools" ''
    # Set a default attribute path
    # When running maintainers/scripts/update.nix this is set automatically,
    # but this allows running this update script directly.
    UPDATE_NIX_ATTR_PATH="''${UPDATE_NIX_ATTR_PATH:-smartmontools}"

    # Update smartmontools
    ${lib.getExe nix-update} "$UPDATE_NIX_ATTR_PATH" --version-regex 'RELEASE_(\d+)_(\d+)(?:_(\d+))?'

    # Update drivedb.h
    branch="origin/$(nix-instantiate --eval --raw --attr "$UPDATE_NIX_ATTR_PATH.src.tag")_DRIVEDB"
    ${lib.getExe nix-update} "$UPDATE_NIX_ATTR_PATH.drivedb" "--version=branch=$branch"
  '';

<<<<<<< HEAD
<<<<<<< HEAD
=======
<<<<<<< HEAD
=======
  __structuredAttrs = true;

>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
  __structuredAttrs = true;

=======
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
  meta = {
    description = "Tools for monitoring the health of hard drives";
    homepage = "https://www.smartmontools.org/";
    license = lib.licenses.gpl2Plus;
    maintainers = with lib.maintainers; [
      Frostman
      samasaur
    ];
    platforms = with lib.platforms; linux ++ darwin;
    mainProgram = "smartctl";
  };
})

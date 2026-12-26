{
  autoreconfHook,
  dejagnu,
  fetchFromGitHub,
  help2man,
  lib,
  nix-update-script,
  pkg-config,
  pkgConfigCheckHook,
  stdenv,
  versionCheckHook,
}:
let
  inherit (lib.lists) optional;
  canExecute = stdenv.buildPlatform.canExecute stdenv.hostPlatform;
in
stdenv.mkDerivation (finalAttrs: {
  pname = "mp4v2";
  version = "2.1.4";

  src = fetchFromGitHub {
    owner = "enzo1982";
    repo = "mp4v2";
    tag = "v${finalAttrs.version}";
    hash = "sha256-7MNKAsIc0ngCLkt7AZNIHQIL8PZFRpP/pSn62IsdCcQ=";
  };

  outputs = [
    "out"
    "dev"
    "lib"
  ]
  ++ optional canExecute "man";

  __structuredAttrs = true;
  strictDeps = true;

  nativeBuildInputs = [
    autoreconfHook
    pkg-config
  ]
  ++ optional canExecute help2man;

  makeFlags = optional (!canExecute) "man1_MANS=";

  enableParallelBuilding = true;

  doCheck = true;
  nativeCheckInputs = [ dejagnu ];

  doInstallCheck = true;
  nativeInstallCheckInputs = [
    pkgConfigCheckHook
    versionCheckHook
  ];
  pkgConfigModules = [ "mp4v2" ];
  versionCheckProgram = "${placeholder "out"}/bin/mp4file";

  passthru.updateScript = nix-update-script { };

  meta = {
    inherit (finalAttrs) pkgConfigModules;
    changelog = "https://github.com/enzo1982/mp4v2/releases/tag/${finalAttrs.src.tag}";
    description = "Library and tools to read, create, and modify MP4 files";
    longDescription = ''
      The MP4v2 library provides an API to create and modify MP4 files as
      defined by ISO-IEC:14496-1:2001 MPEG-4 Systems. This file format is
      derived from Apple's QuickTime file format that has been used as a
      multimedia file format in a variety of platforms and applications. It
      is a very powerful and extensible format that can accommodate
      practically any type of media.
    '';
    homepage = "https://mp4v2.org";
    license =
      with lib.licenses;
      AND [
        bsd2
        bsd3
        isc
        mpl11
      ];
    maintainers = with lib.maintainers; [
      Anton-Latukha
      connor-grady
    ];
    platforms = lib.platforms.unix;
  };
})

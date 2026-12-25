{
  stdenv,
  lib,
  fetchFromGitHub,
  pkg-config,
  libvorbis,
  SDL2,
  nix-update-script,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "wordwarvi";
  version = "1.0.4-unstable-2026-11-24";

  src = fetchFromGitHub {
    owner = "smcameron";
    repo = "wordwarvi";
    rev = "b3899383d239db3b300fb5a5e43956f35e74f922";
    hash = "sha256-EF7R2PlfRG/b0pKm3QeJ1E5kys4tlNSKBgXRSj8YBlg=";
  };

  postPatch = ''
    substituteInPlace Makefile --replace-fail '/bin/rm' 'rm'
  '';

  strictDeps = true;
  __structuredAttrs = true;
  enableParallelBuilding = true;

  nativeBuildInputs = [ pkg-config ];

  buildInputs = [
    libvorbis
    SDL2
  ];

  makeFlags = [
    "PREFIX=${placeholder "out"}"
    "BINDIR=$(PREFIX)/bin"
  ];

  passthru.updateScript = nix-update-script {
    extraArgs = [
      "--version=branch"
      # base the version on release tags (v1.0.4), not other tags
      "--version-regex=v(.*)"
    ];
  };

  meta = {
    description = "Retro-styled side scrolling shoot'em up arcade game";
    homepage = "https://smcameron.github.io/wordwarvi/";
    maintainers = with lib.maintainers; [ marcin-serwin ];
    license =
      with lib.licenses;
      AND [
        gpl2Plus

        # Sounds
        cc-by-30
        cc-by-sa-30
      ];
    platforms = lib.platforms.linux ++ lib.platforms.darwin;
    mainProgram = "wordwarvi";
  };
})

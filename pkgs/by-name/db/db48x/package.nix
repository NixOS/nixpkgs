{
  lib,
  stdenv,
  fetchFromGitHub,
  nix-update-script,

  bash,
  coreutils,
  gnumake,
  pkg-config,

  clang,
  freetype,
  git,
  libGL,
  qt6Packages,
}:
stdenv.mkDerivation (finalAttrs: {
  pname = "db48x";
  version = "0.10.0";

  __structuredAttrs = true;
  strictDeps = true;

  src = fetchFromGitHub {
    fetchSubmodules = true;
    owner = "c3d";
    repo = "db48x";
    tag = "v${finalAttrs.version}";
    hash = "sha256-x5UJcwiDqV1ju9GROVKFcQkrJFJot6j3HEFti/u0Erk=";
  };

  postPatch = ''
    patchShebangs recorder/ tools/ dmcp/
    substituteInPlace recorder/make-it-quick/rules.mk \
        --replace-fail "/bin/date" "${coreutils}/bin/date"
    substituteInPlace recorder/make-it-quick/config.mk \
        --replace-fail "/bin/echo" "${coreutils}/bin/echo"
  '';

  nativeBuildInputs = [
    bash
    coreutils
    freetype
    git

    gnumake
    pkg-config
    qt6Packages.qtbase
    qt6Packages.qtdeclarative
    qt6Packages.qtmultimedia
    qt6Packages.wrapQtAppsHook
  ];

  buildInputs = [
    freetype
    libGL
    qt6Packages.qtbase
    qt6Packages.qtdeclarative
    qt6Packages.qtmultimedia
  ];

  preBuild = ''
    export MAKEFLAGS+="-j $NIX_BUILD_CORES"
  '';

  makeFlags = "sims";

  installPhase = ''
    runHook preInstall
    install -D db48x $out/bin/db48x
    install -D db50x $out/bin/db50x
    runHook postInstall
  '';

  passthru.updateScript = nix-update-script {
    extraArgs = [
      "--version-regex=v(.*)"
    ];
  };

  meta = {
    description = "RPL runtime for the DM42 calculator, in the spirit of HP48/49/50";
    homepage = "https://github.com/c3d/db48x";
    changelog = "https://github.com/c3d/db48x/releases/tag/${finalAttrs.src.tag}";
    license = lib.licenses.lgpl3;
    maintainers = with lib.maintainers; [
      uzlkav
    ];
    mainProgram = "db48x";
    platforms = lib.platforms.unix;
  };
})

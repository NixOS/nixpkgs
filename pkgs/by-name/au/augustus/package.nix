{
  lib,
  stdenv,
  fetchFromGitHub,
  cmake,
  darwin,
  dav1d,
  imagemagick,
  libicns,
  nix-update-script,
  sdl3,
  sdl3-mixer,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "augustus";
  version = "5.0.0";

  __structuredAttrs = true;
  strictDeps = true;

  src = fetchFromGitHub {
    owner = "Keriew";
    repo = "augustus";
    tag = "v${finalAttrs.version}";
    hash = "sha256-kVGakf3pN+nmoKxD5AAerr3ZZNpC7rCCSzzz/W1YZZU=";
    fetchSubmodules = true;
  };

  patches = [ ./darwin-fixes.patch ];

  nativeBuildInputs = [
    cmake
  ]
  ++ lib.optionals stdenv.hostPlatform.isDarwin [
    darwin.sigtool
    libicns
    imagemagick
  ];

  buildInputs = [
    dav1d
    sdl3
    sdl3-mixer
  ];

  cmakeFlags = [
    (lib.cmakeBool "AV1_VIDEO_SUPPORT" true)
    (lib.cmakeBool "EASYAV1_USE_EXTERNAL_DAV1D_LIBRARY" true)
    (lib.cmakeFeature "SDL_VERSION" "3")
  ];

  installPhase = lib.optionalString stdenv.hostPlatform.isDarwin ''
    runHook preInstall
    mkdir -p $out/Applications
    cp -r augustus.app $out/Applications/
    runHook postInstall
  '';

  passthru.updateScript = nix-update-script { };

  meta = {
    description = "Open source re-implementation of Caesar III. Fork of Julius incorporating gameplay changes";
    homepage = "https://github.com/Keriew/augustus";
    changelog = "https://github.com/Keriew/augustus/releases/tag/${finalAttrs.src.tag}";
    license = lib.licenses.agpl3Only;
    maintainers = with lib.maintainers; [
      Thra11
      matteopacini
    ];
    platforms = lib.platforms.unix;
    mainProgram = "augustus";
  };
})

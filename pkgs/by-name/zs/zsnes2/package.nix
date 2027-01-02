{
  lib,
  stdenv,
  fetchFromGitHub,
  desktopToDarwinBundle,
  pkg-config,
  python3,
  libGL,
  libpng,
  pipewire,
  sdl3,
  versionCheckHook,
  writableTmpDirAsHomeHook,
  nix-update-script,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "zsnes2";
  version = "2.3.10";

  __structuredAttrs = true;
  strictDeps = true;

  src = fetchFromGitHub {
    owner = "xyproto";
    repo = "zsnes";
    tag = "v${finalAttrs.version}";
    hash = "sha256-FidE+T80RuuNm6OJztbRclSexCmMMofiJ7zqDmGS6Rc=";
  };

  nativeBuildInputs = [
    pkg-config
    python3
  ]
  ++ lib.optionals stdenv.hostPlatform.isDarwin [ desktopToDarwinBundle ];

  buildInputs = [
    libpng
    sdl3
  ]
  ++ lib.optionals stdenv.hostPlatform.isLinux [
    libGL
    pipewire
  ];

  makeFlags = [ "PREFIX=${placeholder "out"}" ];

  enableParallelBuilding = true;

  doInstallCheck = true;

  nativeInstallCheckInputs = [
    versionCheckHook
    writableTmpDirAsHomeHook
  ];

  versionCheckKeepEnvironment = [ "HOME" ];

  passthru.updateScript = nix-update-script { };

  meta = {
    description = "Maintained fork of zsnes";
    homepage = "https://github.com/xyproto/zsnes";
    changelog = "https://github.com/xyproto/zsnes/releases/tag/${finalAttrs.src.tag}";
    license = lib.licenses.gpl2Only;
    maintainers = with lib.maintainers; [ iedame ];
    mainProgram = "zsnes";
    platforms = lib.platforms.linux ++ lib.platforms.darwin;
  };
})

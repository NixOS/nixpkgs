{
  lib,
  stdenv,
  fetchFromGitHub,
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
  ];

  buildInputs = [
    libGL
    libpng
    pipewire
    sdl3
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
    maintainers = [ ];
    mainProgram = "zsnes";
    platforms = lib.platforms.linux;
  };
})

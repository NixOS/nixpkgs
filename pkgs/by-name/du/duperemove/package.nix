{
  lib,
  stdenv,
  fetchFromGitHub,
  libbsd,
  xxhash,
  pkg-config,
  glib,
  sqlite,
  util-linux,
  versionCheckHook,
  nix-update-script,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "duperemove";
  version = "0.15.2";

  src = fetchFromGitHub {
    owner = "markfasheh";
    repo = "duperemove";
    tag = "v${finalAttrs.version}";
    hash = "sha256-Y3HIqq61bLfZi4XR2RtSyuCPmcWrTxeWvqpTh+3hUjc=";
  };

  outputs = [
    "out"
    "man"
  ];

  postPatch = ''
    substituteInPlace util.c --replace-fail \
      "lscpu" "${lib.getExe' util-linux "lscpu"}"
  '';

  __structuredAttrs = true;
  strictDeps = true;
  enableParallelBuilding = true;

  nativeBuildInputs = [ pkg-config ];
  buildInputs = [
    libbsd
    glib
    sqlite
    util-linux
    xxhash
  ];

  env = {
    PREFIX = placeholder "out";
    VERSION = finalAttrs.version;
    IS_RELEASE = 1;
  };

  doCheck = true;

  doInstallCheck = true;
  nativeInstallCheckInputs = [
    versionCheckHook
  ];

  passthru = {
    updateScript = nix-update-script { };
  };

  meta = {
    description = "Simple tool for finding duplicated extents and submitting them for deduplication";
    homepage = "https://github.com/markfasheh/duperemove";
    changelog = "https://github.com/markfasheh/duperemove/releases/tag/v${finalAttrs.version}";
    license = lib.licenses.gpl2Only;
    maintainers = with lib.maintainers; [
      thoughtpolice
    ];
    platforms = lib.platforms.linux;
    mainProgram = "duperemove";
  };
})

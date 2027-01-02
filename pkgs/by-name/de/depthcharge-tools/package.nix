{
  bzip2,
  dtc,
  fetchFromGitHub,
  gzip,
  lib,
  lz4,
  lzop,
  nix-update-script,
  python3Packages,
  ubootTools,
  vboot-utils,
  xz,
  zstd,
}:
python3Packages.buildPythonApplication (finalAttrs: {
  pname = "depthcharge-tools";
  version = "0.8.0";
  src = fetchFromGitHub {
    owner = "alpernebbi";
    repo = "depthcharge-tools";
    tag = "v${finalAttrs.version}";
    hash = "sha256-EvcXcB+/3iP6CkL/3X+dNQKos9sGpAT1r6N41infOTc=";
  };

  pyproject = true;
  build-system = with python3Packages; [
    setuptools
  ];

  dependencies = with python3Packages; [
    importlib-resources
    importlib-metadata
    packaging
  ];

  makeWrapperArgs = [
    "--suffix"
    "PATH"
    ":"
    "${lib.makeBinPath [
      bzip2
      dtc
      gzip
      lz4
      lzop
      ubootTools
      vboot-utils
      xz
      zstd
    ]}"
  ];

  passthru.updateScript = nix-update-script { };

  meta = {
    description = "Tools to manage the Chrome OS bootloader";
    homepage = "https://gitlab.nura.eco/nura/depthcharge-tools";
    license = lib.licenses.gpl2Plus;
    platforms = lib.platforms.linux;
    maintainers = [ lib.maintainers.ninelore ];
    mainProgram = "depthchargectl";
  };
})

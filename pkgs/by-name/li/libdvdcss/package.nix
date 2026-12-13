{
  lib,
  stdenv,
  fetchFromGitLab,
  meson,
  ninja,
  testers,
  validatePkgConfig,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "libdvdcss";
  version = "1.6.0";

  src = fetchFromGitLab {
    domain = "code.videolan.org";
    owner = "videolan";
    repo = "libdvdcss";
    tag = finalAttrs.version;
    hash = "sha256-DVIdVIchE6NqKBfYkOsQY62TO5bOwL8q2EFRBmHI1Js=";
  };

  nativeBuildInputs = [
    meson
    ninja
    validatePkgConfig
  ];

  passthru.tests.pkg-config = testers.hasPkgConfigModules {
    package = finalAttrs.finalPackage;
    versionCheck = true;
  };

  strictDeps = true;
  __structuredAttrs = true;

  meta = {
    description = "Library for decrypting DVDs";
    homepage = "https://www.videolan.org/developers/libdvdcss.html";
    changelog = "https://code.videolan.org/videolan/libdvdcss/-/blob/${finalAttrs.src.tag}/NEWS";
    license =
      with lib.licenses;
      AND [
        gpl2Plus
        lgpl21Plus # dvdcss/version.h
      ];
    maintainers = with lib.maintainers; [ iamanaws ];
    platforms = lib.platforms.unix;
    pkgConfigModules = [ "libdvdcss" ];
  };
})

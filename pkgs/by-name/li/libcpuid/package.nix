{
  lib,
  stdenv,
  fetchFromGitHub,
  autoreconfHook,
  testers,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "libcpuid";
  version = "0.8.2";

  src = fetchFromGitHub {
    owner = "anrieff";
    repo = "libcpuid";
    tag = "v${finalAttrs.version}";
    hash = "sha256-RURoeuiElYT+abMsSjV8Wpn923CvSJW5/BSoUBPEHGA=";
  };

  nativeBuildInputs = [ autoreconfHook ];

  strictDeps = true;

  outputs = [
    "out"
    "dev"
  ];

  passthru.tests.pkg-config = testers.testMetaPkgConfig finalAttrs.finalPackage;

  __structuredAttrs = true;

  meta = {
    homepage = "https://libcpuid.sourceforge.net/";
    description = "Small C library for CPU detection and feature extraction";
    mainProgram = "cpuid_tool";
    changelog = "https://raw.githubusercontent.com/anrieff/libcpuid/master/ChangeLog";
    license = lib.licenses.bsd2;
    maintainers = [
    ];
    platforms = lib.platforms.x86 ++ lib.platforms.arm ++ lib.platforms.aarch64;
    pkgConfigModules = [ "libcpuid" ];
  };
})

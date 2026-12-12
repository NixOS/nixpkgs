{
  lib,
  stdenv,
  fetchFromGitHub,
  meson,
  ninja,
  testers,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "liblc3";
  version = "1.1.3";

  src = fetchFromGitHub {
    owner = "google";
    repo = "liblc3";
    tag = "v${finalAttrs.version}";
    hash = "sha256-4KsvCQ1JZaj0yCT7En7ZcNk0rA8LyDwwcSga2IoVd6A=";
  };

  outputs = [
    "out"
    "dev"
  ];

  nativeBuildInputs = [
    meson
    ninja
  ];

  strictDeps = true;
  __structuredAttrs = true;

  passthru.tests.pkg-config = testers.testMetaPkgConfig finalAttrs.finalPackage;

  meta = {
    description = "LC3 (Low Complexity Communication Codec) is an efficient low latency audio codec";
    homepage = "https://github.com/google/liblc3";
    license = lib.licenses.asl20;
    platforms = lib.platforms.unix;
    maintainers = with lib.maintainers; [ jansol ];
    pkgConfigModules = [ "lc3" ];
  };
})

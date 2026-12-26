{
  lib,
  stdenv,
  fetchFromGitHub,
  autoreconfHook,
  pkg-config,
  libqb,
  libxml2,
  libnl,
  lksctp-tools,
  nss,
  openssl,
  bzip2,
  lzo,
  lz4,
  xz,
  zlib,
  zstd,
  doxygen,
  testers,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "kronosnet";
  version = "1.33";

  strictDeps = true;
  __structuredAttrs = true;

  src = fetchFromGitHub {
    owner = "kronosnet";
    repo = "kronosnet";
    tag = "v${finalAttrs.version}";
    # Upstream uses `export-subst` to inject the ref names into
    # `.gitarchivever`, and were previously observed removing published tags.
    # We write our own .gitarchivever so that FODs remain stable.
    postFetch = ''
      echo "ref names: (tag: v${finalAttrs.version})" > "$out/.gitarchivever"
    '';
    hash = "sha256-lo+zM6qS+0m3Umtu3MY2hKk5kXkeEioG7fMDa6hpUog=";
  };

  nativeBuildInputs = [
    autoreconfHook
    pkg-config
    doxygen
  ];

  buildInputs = [
    libqb
    libxml2
    libnl
    lksctp-tools
    nss
    openssl
    bzip2
    lzo
    lz4
    xz
    zlib
    zstd
  ];

  passthru.tests.pkg-config = testers.testMetaPkgConfig finalAttrs.finalPackage;

  meta = {
    description = "VPN on steroids";
    homepage = "https://kronosnet.org/";
    license = with lib.licenses; [
      lgpl21Plus
      gpl2Plus
    ];
    maintainers = with lib.maintainers; [ ryantm ];
    pkgConfigModules = [
      "libknet"
      "libnozzle"
    ];
  };
})

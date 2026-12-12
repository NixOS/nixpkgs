{
  lib,
  stdenv,
  meson,
  ninja,
  pkg-config,
  fetchFromGitHub,
  libcap_ng,
  systemd,
  zlib,
  check,
  nixosTests,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "iodine";
  version = "0.9.1";

  src = fetchFromGitHub {
    owner = "yarrick";
    repo = "iodine";
    tag = "v${finalAttrs.version}";
    hash = "sha256-vXxQqXr2qgU6eQeYjByrpG0H925yZoMfrOklqYKprXo=";
  };

  buildInputs = [
    zlib
  ]
  ++ lib.optionals stdenv.hostPlatform.isLinux [
    libcap_ng
    systemd
  ];

  mesonFlags = lib.optionals stdenv.hostPlatform.isLinux [
    (lib.mesonEnable "selinux" false)
  ];

  nativeBuildInputs = [
    meson
    ninja
    pkg-config
  ];

  checkInputs = [ check ];
  doCheck = true;
  passthru.tests = {
    inherit (nixosTests) iodine;
  };

  meta = {
    homepage = "https://code.kryo.se/iodine/";
    description = "Tool to tunnel IPv4 data through a DNS server";
    license = lib.licenses.isc;
    platforms = lib.platforms.unix;
    maintainers = [ ];
  };
})

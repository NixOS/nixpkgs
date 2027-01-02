{
  lib,
  stdenv,
  meson,
  ninja,
  pkg-config,
  fetchFromGitHub,
  fetchpatch2,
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

  patches = [
    # Fix tests in the nix sandbox
    (fetchpatch2 {
      url = "https://github.com/yarrick/iodine/commit/82c365fb2d2d0c06b46e97796a00b91b818b5cec.patch";
      hash = "sha256-+Fuwkj/S/UsXHvWeoLHR1J2l6Obj2aopalMvHJCTXiE=";
    })
  ];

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
    maintainers = with lib.maintainers; [ enovamaker ];
  };
})

{
  lib,
  stdenv,
  coreutils,
  fetchFromGitHub,
  nixosTests,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "tayga";
  version = "0.9.7";

  src = fetchFromGitHub {
    owner = "apalrd";
    repo = "tayga";
    tag = finalAttrs.version;
    hash = "sha256-unzm7Q7ucJ97rWNqVYZ5BM/bYDQ9ANXWq2JxbdE1S1U=";
  };

  makeFlags = [
    "prefix=${placeholder "out"}"
  ];

  installFlags = [
    "WITH_SYSTEMD=1"
    "sbindir=${placeholder "out"}/bin"
    "sysconfdir=${placeholder "out"}/etc"
    "servicedir=${placeholder "out"}/lib/systemd/system"
  ];

  postInstall = ''
    substituteInPlace "$out/lib/systemd/system/tayga@.service" \
      --replace-fail "ExecSearchPath=/usr/local/sbin:/usr/sbin" "" \
      --replace-fail "ExecStart=tayga" "ExecStart=$out/bin/tayga" \
      --replace-fail "/bin/kill" "${lib.getExe' coreutils "kill"}"
  '';

  env = lib.optionalAttrs stdenv.hostPlatform.is32bit {
    NIX_CFLAGS_COMPILE = "-D_TIME_BITS=64 -D_FILE_OFFSET_BITS=64";
  };

  passthru.tests.tayga = nixosTests.tayga;

  doCheck = true;

  meta = {
    description = "Userland stateless NAT64 daemon";
    longDescription = ''
      TAYGA is an out-of-kernel stateless NAT64 implementation
      for Linux that uses the TUN driver to exchange IPv4 and
      IPv6 packets with the kernel.
      It is intended to provide production-quality NAT64 service
      for networks where dedicated NAT64 hardware would be overkill.
    '';
    homepage = "https://github.com/apalrd/tayga";
    license = lib.licenses.gpl2Plus;
    maintainers = with lib.maintainers; [ _0x4A6F ];
    platforms = lib.platforms.linux;
    mainProgram = "tayga";
  };
})

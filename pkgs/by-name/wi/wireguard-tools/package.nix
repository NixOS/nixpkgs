{
  lib,
  stdenv,
  fetchzip,
  nixosTests,
  coreutils,
  iptables,
  iproute2,
  makeWrapper,
  openresolv,
  procps,
  bash,
  freebsd,
  wireguard-go,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "wireguard-tools";
  version = "1.0.20260223";

  src = fetchzip {
    url = "https://git.zx2c4.com/wireguard-tools/snapshot/wireguard-tools-${finalAttrs.version}.tar.xz";
    sha256 = "sha256-jOFEE9CcCjU52nPO/+ib72rqki7H1qkIinv7Z8yWQBA=";
  };

  outputs = [
    "out"
    "man"
  ];

  sourceRoot = "${finalAttrs.src.name}/src";

  nativeBuildInputs = [ makeWrapper ];

  buildInputs = [ bash ] ++ lib.optionals stdenv.hostPlatform.isFreeBSD [ freebsd.libnv ];

  makeFlags = [
    "PLATFORM=${stdenv.hostPlatform.parsed.kernel.name}"
    "DESTDIR=$(out)"
    "PREFIX=/"
    "WITH_BASHCOMPLETION=yes"
    "WITH_SYSTEMDUNITS=yes"
    "WITH_WGQUICK=yes"
  ];

  postFixup = ''
    substituteInPlace $out/lib/systemd/system/wg-quick@.service \
      --replace /usr/bin $out/bin
  ''
  + lib.optionalString stdenv.hostPlatform.isLinux ''
    for f in $out/bin/*; do
      # Which firewall and resolvconf implementations to use should be determined by the
      # environment, we provide the "default" ones as fallback.
      wrapProgram $f \
        --prefix PATH : ${
          lib.makeBinPath [
            procps
            iproute2
          ]
        } \
        --suffix PATH : ${
          lib.makeBinPath [
            coreutils
            iptables
            openresolv
          ]
        }
    done
  ''
  + lib.optionalString stdenv.hostPlatform.isDarwin ''
    for f in $out/bin/*; do
      wrapProgram $f \
        --prefix PATH : ${lib.makeBinPath [ wireguard-go ]}
    done
  '';

  passthru = {
    updateScript = ./update.sh;
    tests = nixosTests.wireguard;
  };

  meta = {
    description = "Tools for the WireGuard secure network tunnel";
    longDescription = ''
      Supplies the main userspace tooling for using and configuring WireGuard tunnels, including the wg(8) and wg-quick(8) utilities.
      - wg : the configuration utility for getting and setting the configuration of WireGuard tunnel interfaces. The interfaces
        themselves can be added and removed using ip-link(8) and their IP addresses and routing tables can be set using ip-address(8)
        and ip-route(8). The wg utility provides a series of sub-commands for changing WireGuard-specific aspects of WireGuard interfaces.
      - wg-quick : an extremely simple script for easily bringing up a WireGuard interface, suitable for a few common use cases.
    '';
    downloadPage = "https://git.zx2c4.com/wireguard-tools/refs/";
    homepage = "https://www.wireguard.com/";
    license = lib.licenses.gpl2Only;
    maintainers = with lib.maintainers; [
      zx2c4
      ma27
    ];
    mainProgram = "wg";
    platforms = lib.platforms.unix;
  };
})

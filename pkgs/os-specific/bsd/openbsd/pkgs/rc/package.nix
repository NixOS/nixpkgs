{
  lib,
  mkDerivation,
  bsdSetupHook,
}:
mkDerivation {
  pname = "rc";
  path = "etc";

  patches = [
    ./boot-phases.patch
    ./binsh-is-bash.patch
  ];

  noCC = true;
  nativeBuildInputs = [ bsdSetupHook ];
  dontBuild = true;
  skipIncludesPhase = true;

  installPhase = ''
    runHook preInstall

    install -Dm755 rc "$out/etc/rc"
    install -Dm644 -t "$out/etc" netstart protocols services
    install -Dm644 rc.d/rc.subr "$out/etc/rc.d/rc.subr"

    runHook postInstall
  '';

  meta = {
    description = "System startup scripts and network databases for OpenBSD";
    license =
      with lib.licenses;
      AND [
        cc0 # IANA protocol and service assignments
        isc # rc.d/rc.subr
        free # rc and netstart specify no license. See https://www.openbsd.org/policy.html
      ];
  };
}

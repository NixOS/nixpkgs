{
  lib,
  stdenvNoCC,
  fetchurl,
  python3,
  makeWrapper,
}:

stdenvNoCC.mkDerivation (finalAttrs: {
  pname = "iis-honeypot";
  version = "1.0.1";

  src = fetchurl {
    url = "https://github.com/gncnpk/nemesiis-honeypot/archive/refs/tags/v${finalAttrs.version}.tar.gz";
    hash = "sha256-XTkrNk2lwDwHFMjhWfron80nRxIn5XSEIjz570o81Fg=";
  };

  strictDeps = true;
  __structuredAttrs = true;

  nativeBuildInputs = [ makeWrapper ];

  dontBuild = true;

  installPhase = ''
    runHook preInstall
    install -Dm755 iis-honeypot.py $out/bin/iis-honeypot.py
    install -Dm644 iisstart.png $out/share/iis-honeypot/iisstart.png
    install -Dm644 iisstart.png $out/bin/iisstart.png
    install -Dm644 iis-honeypot.conf.example $out/share/iis-honeypot/iis-honeypot.conf.example
    install -Dm644 iis-honeypot.1 $out/share/man/man1/iis-honeypot.1
    makeWrapper ${lib.getExe python3} $out/bin/iis-honeypot \
      --add-flags $out/bin/iis-honeypot.py
    runHook postInstall
  '';

  meta = {
    description = "Low-interaction IIS honeypot for defensive research and detection";
    longDescription = ''
      Low-interaction honeypot that emulates a default Microsoft IIS site.
      It does not run Windows, .NET, or IIS, and it never executes request
      content. It logs every request as JSON, flags likely exploit attempts,
      and can optionally report attacker IP addresses to AbuseIPDB and
      Spamhaus. Reporting is off by default.
    '';
    homepage = "https://github.com/gncnpk/nemesiis-honeypot";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [ gncnpk ];
    mainProgram = "iis-honeypot";
    platforms = lib.platforms.all;
  };
})

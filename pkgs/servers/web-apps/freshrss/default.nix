{
  stdenvNoCC,
  lib,
  fetchFromGitHub,
  nixosTests,
  nix-update-script,
  php,
}:

stdenvNoCC.mkDerivation rec {
  pname = "FreshRSS";
  version = "1.31.1";

  src = fetchFromGitHub {
    owner = "FreshRSS";
    repo = "FreshRSS";
    rev = version;
    hash = "sha256-w2iufl3jBEoW0AA08MCjHQk2ZiU80/mtPafIzAiusOY=";
  };

  postPatch = ''
    patchShebangs cli/*.php app/actualize_script.php
  '';

  buildInputs = [ php ];

  # There's nothing to build.
  dontBuild = true;

  installPhase = ''
    runHook preInstall
    mkdir -p $out
    cp -vr * $out/
    runHook postInstall
  '';

  passthru = {
    tests = {
      inherit (nixosTests) freshrss;
    };
    updateScript = nix-update-script { };
  };

  meta = {
    description = "FreshRSS is a free, self-hostable RSS aggregator";
    homepage = "https://www.freshrss.org/";
    identifiers.cpeParts = lib.meta.cpeFullVersionWithVendor "freshrss" version;
    license = lib.licenses.agpl3Plus;
    maintainers = with lib.maintainers; [
      stunkymonkey
    ];
  };
}

{
  home-assistant-custom-components,
  stdenv,
}:

stdenv.mkDerivation {
  inherit (home-assistant-custom-components.flightradar24)
    pname
    version
    src
    meta
    ;

  installPhase = ''
    runHook preInstall

    mkdir $out
    cp custom_components/flightradar24/frontend/flightradar24-*.js $out/

    runHook postInstall
  '';

  passthru.entrypoints = [
    "flightradar24-card.js"
    "flightradar24-most-tracked-card.js"
    "flightradar24-tracking-card.js"
  ];
}

{
  lib,
  stdenv,
  fetchFromGitHub,
  pkg-config,
  wrapGAppsHook3,
  gtk3,
}:
stdenv.mkDerivation {
  pname = "tek4010";
  version = "1.9-unstable-2026-03-17";

  src = fetchFromGitHub {
    owner = "Llamato";
    repo = "Tek4010";
    rev = "60fa327390de8b9c9d4b4e6a4e2d34411af294e5";
    hash = "sha256-5wUEIdiZSbC2yq0pCU2lVdwaa+QEADIZOqEGYa7mH4c=";
  };

  strictDeps = true;
  __structuredAttrs = true;

  nativeBuildInputs = [
    pkg-config
    wrapGAppsHook3
  ];

  buildInputs = [
    gtk3
  ];

  postPatch = ''
    substituteInPlace makefile --replace-fail 'pkg-config' "${pkg-config}/bin/pkg-config"
  '';

  makeFlags = [
    "CC=${stdenv.cc.targetPrefix}cc"
  ];

  installPhase = ''
    runHook preInstall
    install -Dm755 tek4010 $out/bin/tek4010
    runHook postInstall
  '';

  meta = with lib; {
    description = "Tektronix 4010 storage-tube terminal emulator";
    homepage = "https://github.com/Llamato/Tek4010";
    license = licenses.gpl3Plus;
    maintainers = with maintainers; [ llamato ];
    platforms = platforms.linux ++ platforms.darwin;
  };
}

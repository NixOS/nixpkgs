{
  lib,
  buildNpmPackage,
  fetchFromGitHub,
}:

buildNpmPackage rec {
  pname = "apexcharts-card";
  version = "2.2.4";

  src = fetchFromGitHub {
    owner = "RomRider";
    repo = "apexcharts-card";
    rev = "v${version}";
    hash = "sha256-wsd8609e/T3Q7NgpgJSQCth8wsObxvtimUvVe8giBxs=";
  };

  npmDepsHash = "sha256-mdVLudInGfHXvz6NVzifGAOOA3wpOB4Czbjxsa+sEyQ=";

  installPhase = ''
    runHook preInstall

    mkdir $out
    cp -R dist/* $out/

    runHook postInstall
  '';

  meta = {
    description = "Lovelace card to display advanced graphs and charts based on ApexChartsJS for Home Assistant";
    homepage = "https://github.com/RomRider/apexcharts-card";
    changelog = "https://github.com/RomRider/apexcharts-card/blob/${src.rev}/CHANGELOG.md";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [ hexa ];
    platforms = lib.platforms.all;
  };
}

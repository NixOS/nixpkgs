{
  lib,
  buildNpmPackage,
  fetchFromGitHub,
}:

buildNpmPackage rec {
  pname = "apexcharts-card";
  version = "3.2.0";

  src = fetchFromGitHub {
    owner = "RomRider";
    repo = "apexcharts-card";
    rev = "v${version}";
    hash = "sha256-VyH1JBL8zlfR1HaoW0//KyhN9yozBpjd1WjR/TdKU8A=";
  };

  npmDepsHash = "sha256-OXs+DNszZB0beeMU0oS5hT8V5Z3VndKC0sl2dpwziFw=";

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

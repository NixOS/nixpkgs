{
  stdenv,
  pkgsBuildBuild,
  fetchFromGitHub,
  lib,
  nix-update-script,
}:

let
  generator = pkgsBuildBuild.buildGoModule rec {
    pname = "v2ray-domain-list-community";
<<<<<<< HEAD
<<<<<<< HEAD
    version = "20261205032744";
=======
<<<<<<< HEAD
    version = "20261205032744";
=======
    version = "20261212083538";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
    version = "20261212083538";
=======
    version = "20261205032744";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
    src = fetchFromGitHub {
      owner = "v2fly";
      repo = "domain-list-community";
      rev = version;
<<<<<<< HEAD
<<<<<<< HEAD
      hash = "sha256-IqxBAi5CkVnYrEoBo3q611r1u5lAy7yrREq1iZ/ur30=";
=======
<<<<<<< HEAD
      hash = "sha256-IqxBAi5CkVnYrEoBo3q611r1u5lAy7yrREq1iZ/ur30=";
=======
      hash = "sha256-GjyGmmZgaBINC/8mNL1td811xnJznCaFIhKFnUaxlKQ=";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
      hash = "sha256-GjyGmmZgaBINC/8mNL1td811xnJznCaFIhKFnUaxlKQ=";
=======
      hash = "sha256-IqxBAi5CkVnYrEoBo3q611r1u5lAy7yrREq1iZ/ur30=";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
    };
    vendorHash = "sha256-sxmdef7HYrzwDRRkrazYatODKU1KM7Te1HXKN+IrHV0=";
    __structuredAttrs = true;
    meta = {
      description = "Community managed domain list";
      homepage = "https://github.com/v2fly/domain-list-community";
      license = lib.licenses.mit;
      maintainers = with lib.maintainers; [ nickcao ];
    };
  };
in
stdenv.mkDerivation {
  inherit (generator)
    pname
    version
    src
    meta
    ;
  __structuredAttrs = true;
  strictDeps = true;
  buildPhase = ''
    runHook preBuild
    ${generator}/bin/domain-list-community -datapath $src/data
    ${generator}/bin/datdump --inputdata=dlc.dat --exportlists=_all_
    runHook postBuild
  '';
  installPhase = ''
    runHook preInstall
    install -Dm644 dlc.dat           $out/share/v2ray/geosite.dat
    install -Dm644 dlc.dat_plain.yml $out/share/v2ray/geosite.dat_plain.yml
    runHook postInstall
  '';
  passthru = {
    inherit generator;
    updateScript = nix-update-script { };
  };
}

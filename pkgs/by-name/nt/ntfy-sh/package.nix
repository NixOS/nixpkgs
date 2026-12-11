{
  lib,
  buildGoModule,
  fetchFromGitHub,
  buildNpmPackage,
  nixosTests,
  debianutils,
  mkdocs,
  python3,
  python3Packages,
  runtimeShell,
}:

buildGoModule (
  finalAttrs:

  let
    ui = buildNpmPackage {
      inherit (finalAttrs) src version;
      pname = "ntfy-sh-ui";
<<<<<<< HEAD
<<<<<<< HEAD
      npmDepsHash = "sha256-pdqi756KHUxSqRQNTQ2sU8dVfouZxtFPcmnDScUXLUs=";
=======
<<<<<<< HEAD
      npmDepsHash = "sha256-pdqi756KHUxSqRQNTQ2sU8dVfouZxtFPcmnDScUXLUs=";
=======
      npmDepsHash = "sha256-wb4RX6+c4Xj/Y7tW/OhWA90Rf4cjQHob5k96V/5nrPw=";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
      npmDepsHash = "sha256-wb4RX6+c4Xj/Y7tW/OhWA90Rf4cjQHob5k96V/5nrPw=";
=======
      npmDepsHash = "sha256-pdqi756KHUxSqRQNTQ2sU8dVfouZxtFPcmnDScUXLUs=";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)

      prePatch = ''
        cd web/
      '';

      installPhase = ''
        runHook preInstall

        mv build/index.html build/app.html
        rm build/config.js
        mkdir -p $out
        mv build/ $out/site

        runHook postInstall
      '';
    };
  in
  {
    pname = "ntfy-sh";
<<<<<<< HEAD
<<<<<<< HEAD
    version = "2.38.3";
=======
<<<<<<< HEAD
    version = "2.38.3";
=======
    version = "2.38.4";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
    version = "2.38.4";
=======
    version = "2.38.3";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)

    src = fetchFromGitHub {
      owner = "binwiederhier";
      repo = "ntfy";
      tag = "v${finalAttrs.version}";
<<<<<<< HEAD
<<<<<<< HEAD
=======
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
<<<<<<< HEAD
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
      hash = "sha256-rMjRzfFP0EsMeSzpuLYUSR3ZEZhxT68FHuYvkNlUvrk=";
    };

    vendorHash = "sha256-95LnVy64ZHTx7bDoWeyvDME2T7nHf51y6+CaokW8R/Q=";
<<<<<<< HEAD
=======
=======
=======
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
      hash = "sha256-YV62FvYO8gn1/CAB2YvoBoNAMx8Xrjjj9M9Zyb/4Mxo=";
    };

    vendorHash = "sha256-SkkT1/x/qrm4IIAv9jBk0lyzaplcQShCLkCDPKkjZwQ=";
<<<<<<< HEAD
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
=======
      hash = "sha256-rMjRzfFP0EsMeSzpuLYUSR3ZEZhxT68FHuYvkNlUvrk=";
    };

    vendorHash = "sha256-95LnVy64ZHTx7bDoWeyvDME2T7nHf51y6+CaokW8R/Q=";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)

    doCheck = false;

    ldflags = [
      "-s"
      "-w"
      "-X main.version=${finalAttrs.version}"
    ];

    excludedPackages = [
      # main module (heckel.io/ntfy/v2) does not contain package heckel.io/ntfy/v2/tools/loadtest
      "tools/loadtest"
    ];

    nativeBuildInputs = [
      debianutils
      mkdocs
      python3
      python3Packages.mkdocs-material
      python3Packages.mkdocs-minify-plugin
    ];

    postPatch = ''
      sed -i 's# /bin/echo# echo#' Makefile
      substituteInPlace \
          cmd/subscribe_unix.go \
          cmd/subscribe_darwin.go \
        --replace \
          'scriptLauncher = []string{"sh", "-c"}' \
          'scriptLauncher = []string{"${runtimeShell}", "-c"}'
    '';

    preBuild = ''
      cp -r ${ui}/site/ server/
      make docs-build
    '';

    passthru = {
      updateScript = ./update.sh;
      tests.ntfy-sh = nixosTests.ntfy-sh;
    };

    meta = {
      description = "Send push notifications to your phone or desktop via PUT/POST";
      homepage = "https://ntfy.sh";
      changelog = "https://github.com/binwiederhier/ntfy/releases/tag/v${finalAttrs.version}";
      license = lib.licenses.asl20;
      maintainers = with lib.maintainers; [
        arjan-s
        fpletz
        matthiasbeyer
      ];
      mainProgram = "ntfy";
    };
  }
)

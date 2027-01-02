{
  lib,
  stdenv,
  fetchurl,
  doxygen,
  mandoc,
  meson,
  ninja,
  pkg-config,
  python3,
  sphinx,
  sphinxygen,
  writeScript,
  testers,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "serd";
  version = "0.32.10";

  outputs = [
    "out"
    "dev"
    "doc"
    "man"
  ];

  src = fetchurl {
    url = "https://download.drobilla.net/serd-${finalAttrs.version}.tar.xz";
    hash = "sha256-sOk7SeUvAaBJR1t4hu8UBAcRWjLTseXcX5UUHIgnXRw=";
  };

  nativeBuildInputs = [
    doxygen
    mandoc
    meson
    ninja
    pkg-config
    python3
    sphinx
    sphinxygen
  ];

  strictDeps = true;

  postPatch = ''
    patchShebangs .
  '';

  passthru = {
    updateScript = writeScript "update-poke" ''
      #!/usr/bin/env nix-shell
      #!nix-shell -i bash -p curl pcre2 common-updater-scripts

      set -eu -o pipefail

      # Expect links in format of 'serd-0.30.16.tar.xz"' in the download directory
      new_version="$(curl -s https://download.drobilla.net/ |
          pcre2grep -o1 'serd-([0-9.]+)\.tar\.xz' |
          sort -V | tail -n1)"
      update-source-version ${finalAttrs.pname} "$new_version"
    '';
    tests.pkg-config = testers.testMetaPkgConfig finalAttrs.finalPackage;
  };

  __structuredAttrs = true;

  meta = {
    description = "Lightweight C library for RDF syntax which supports reading and writing Turtle and NTriples";
    homepage = "https://drobilla.net/software/serd";
    license = lib.licenses.isc;
    maintainers = with lib.maintainers; [ samueltardieu ];
    mainProgram = "serdi";
    platforms = lib.platforms.unix;
    pkgConfigModules = [ "serd-0" ];
  };
})

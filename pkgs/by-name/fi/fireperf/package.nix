{
  lib,
  stdenv,
  fetchurl,
  bash,
  pkg-config,
  ncurses,
  intltool,
  liburing,
  asciidoc,
  libxslt,
  docbook-xsl-nons,
  writeShellApplication,
  curl,
  gnugrep,
  common-updater-scripts,
}:
stdenv.mkDerivation (finalAttrs: {
  pname = "fireperf";
  version = "0.4.0";

  strictDeps = true;
  __structuredAttrs = true;

  src = fetchurl {
    url = "https://source.ipfire.org/releases/fireperf/fireperf-${finalAttrs.version}.tar.xz";
    hash = "sha256-u2PeTp2xPHLYGzv3l+6B1ruuCk+rRV9xINPHLWi1G4M=";
  };

  # zerocopy.sh is correctly patched by patchShebangs. However, its writes
  # its own script - so, we have to patch the code that it uses to generate
  # that script.
  postPatch = ''
    substituteInPlace tests/zerocopy.sh \
      --replace-fail "#!/bin/bash" "#!${lib.getExe bash}"
  '';

  nativeBuildInputs = [
    asciidoc
    docbook-xsl-nons
    intltool
    libxslt
    pkg-config
  ];

  buildInputs = [
    liburing
    ncurses
  ];

  doCheck = true;

  # The standard nix-update-script doesn't work for this source. We just
  # grep that page for the latest version since the latest version seems
  # to come last on the page.
  passthru.updateScript = lib.getExe (writeShellApplication {
    name = "update-${finalAttrs.pname}";
    runtimeInputs = [
      curl
      gnugrep
      common-updater-scripts
    ];
    text = ''
      latest_version="$(curl https://source.ipfire.org/releases/fireperf/ | grep -Po 'fireperf-\K[0-9.]+(?=\.tar)' | tail -1)"
      update-source-version fireperf "$latest_version"
    '';
  });

  meta = {
    description = "Find out what your network can really take - and what is in between";
    license = lib.licenses.gpl3Plus;
    maintainers = with lib.maintainers; [ dagenix ];
    platforms = lib.platforms.linux;
    homepage = "https://www.ipfire.org/fireperf";
    downloadPage = "https://source.ipfire.org/releases/fireperf/";
  };
})

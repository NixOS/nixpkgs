{
  lib,
  stdenvNoCC,
  fetchurl,
  nixosTests,
  bashNonInteractive,
}:

stdenvNoCC.mkDerivation rec {
  pname = "mediawiki";
  version = "1.46.3";

  src = fetchurl {
    url = "https://releases.wikimedia.org/mediawiki/${lib.versions.majorMinor version}/mediawiki-${version}.tar.gz";
    hash = "sha256-x0mHzC2nyIw2RMEGomTMVYwwJvL5rWMqNGWSWvs6E5U=";
  };

  strictDeps = true;
  __structuredAttrs = true;

  buildInputs = [
    bashNonInteractive # Shebangs of the extension and maintenance scripts
  ];

  patches = [
    # NixOS runs the update script on every start as we might need to run some migrations.
    # Normally this clears all active sessions, for usability we do not do that.
    ./keep-session-object-cache.diff
  ];

  postPatch = ''
    substituteInPlace includes/Installer/CliInstaller.php \
      --replace-fail '$vars = Installer::getExistingLocalSettings();' '$vars = null;'
  '';

  installPhase = ''
    runHook preInstall

    mkdir -p $out/share/mediawiki
    cp -r * $out/share/mediawiki
    echo "<?php
      return require(getenv('MEDIAWIKI_CONFIG'));
    ?>" > $out/share/mediawiki/LocalSettings.php

    runHook postInstall
  '';

  passthru.tests = {
    inherit (nixosTests.mediawiki) mysql postgresql;
  };

  meta = {
    description = "Collaborative editing software that runs Wikipedia";
    license = lib.licenses.gpl2Plus;
    homepage = "https://www.mediawiki.org/";
    platforms = lib.platforms.all;
    maintainers = with lib.maintainers; [
      # for the C3D2
      SuperSandro2000
    ];
  };
}

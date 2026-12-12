{
  lib,
  stdenv,
  fetchurl,
  bashNonInteractive,
  libiconv,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "mtools";
  version = "4.0.50";

  src = fetchurl {
    url = "mirror://gnu/mtools/mtools-${finalAttrs.version}.tar.bz2";
    hash = "sha256-86WObPwmNLA8JARCVI47ABA2kjV6/Cjh5xBHRN1keLU=";
  };

  outputs = [
    "out"
    "info"
    "man"
  ];

  strictDeps = true;

  buildInputs = [
    bashNonInteractive # Shebangs of the installed scripts
  ]
  ++ lib.optional stdenv.hostPlatform.isDarwin libiconv;

  enableParallelBuilding = true;

  doCheck = true;

  # install example config file
  # mtools(1) and mtools(5) reference the file so it should exist
  postInstall = ''
    install -Dm444 mtools.conf -t $out/etc/
  '';

  passthru = {
    updateScript = ./update.sh;
  };

  __structuredAttrs = true;

  meta = {
    homepage = "https://www.gnu.org/software/mtools/";
    description = "Utilities to access MS-DOS disks";
    platforms = lib.platforms.unix;
    license = lib.licenses.AND [
      lib.licenses.gpl3Plus
      lib.licenses.fdl13Plus
    ];
    maintainers = with lib.maintainers; [
      quantenzitrone
      kamadorueda
    ];
  };
})

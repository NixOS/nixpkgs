{
  stdenv,
  lib,
  fetchFromGitHub,
  autoreconfHook,
  bashNonInteractive,
  flex,
  bison,
  xmlto,
  docbook-xsl-nons,
  docbook_xml_dtd_44,
  swig,
  perl,
  python3,
  udevCheckHook,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "comedilib";
  version = "0.12.0";

  src = fetchFromGitHub {
    owner = "Linux-Comedi";
    repo = "comedilib";
    tag = "r${lib.replaceStrings [ "." ] [ "_" ] finalAttrs.version}";
    hash = "sha256-3Hl6CHRvSzpNXXT6Z8RRbKKM/DS46+eORF9uYXgT2k0=";
  };

  strictDeps = true;
  __structuredAttrs = true;

  nativeBuildInputs = [
    autoreconfHook
    flex
    bison
    swig
    xmlto
    docbook_xml_dtd_44
    docbook-xsl-nons
    python3
    perl
    udevCheckHook
  ];

  buildInputs = [
    bashNonInteractive # Shebang of etc/pcmcia/comedi
  ];

  preConfigure = ''
    patchShebangs --build doc/mkref doc/mkdr perl/Comedi.pm
  '';

  configureFlags = [
    "--with-udev-hotplug=${placeholder "out"}/lib"
    "--sysconfdir=${placeholder "out"}/etc"
  ];

  doInstallCheck = true;

  outputs = [
    "out"
    "dev"
    "man"
    "doc"
  ];

  meta = {
    description = "Linux Control and Measurement Device Interface Library";
    homepage = "https://github.com/Linux-Comedi/comedilib";
    license = lib.licenses.lgpl21;
    maintainers = with lib.maintainers; [ doronbehar ];
    platforms = lib.platforms.linux;
  };
})

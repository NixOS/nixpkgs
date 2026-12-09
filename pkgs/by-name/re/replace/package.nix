{
  lib,
  stdenv,
  fetchurl,
  coreutils,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "replace";
  version = "2.24";

  src = fetchurl {
    url = "http://hpux.connect.org.uk/ftp/hpux/Users/replace-${finalAttrs.version}/replace-${finalAttrs.version}-src-11.31.tar.gz";
    sha256 = "18hkwhaz25s6209n5mpx9hmkyznlzygqj488p2l7nvp9zrlxb9sf";
  };

  makeFlags = [
    "TREE=$(out)"
    "MANTREE=$(TREE)/share/man"
    "CC=${stdenv.cc.targetPrefix}cc"
  ];

  preBuild = ''
    substituteInPlace replace.h \
        --replace-fail '/bin/mv' ${lib.getExe' coreutils "mv"}
  '';

  preInstall = "mkdir -p $out/share/man";
  postInstall = ''
    mv $out/bin/replace $out/bin/replace-literal

    # Required for license compliance
    mkdir -p $out/share/doc/replace
    cp README $out/share/doc/replace/README
  '';

  patches = [ ./malloc.patch ];

  meta = {
    description = "Tool to replace verbatim strings";
    homepage = "https://replace.richardlloyd.org.uk/";
    mainProgram = "replace-literal";
    maintainers = [ lib.maintainers.me-and ];
    platforms = lib.platforms.unix;
    # From HPUX.Install in the source package:
    #
    #     This software is freely modifiable and re-distributable, providing
    #     the original unmodified text of the README is supplied with any
    #     re-distribution.
    license = lib.licenses.free;
  };
})

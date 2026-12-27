{
  lib,
  stdenv,
  fetchurl,
  pkg-config,
  autoreconfHook,
  makeWrapper,
  bash,
  perlPackages,
  ocamlPackages,
  libxml2,
  libintl,
}:

stdenv.mkDerivation rec {
  pname = "hivex";
  version = "1.3.26";

  src = fetchurl {
    url = "https://libguestfs.org/download/hivex/hivex-${version}.tar.gz";
    hash = "sha256-6d3G2sYxRritmqGa2AvVovcrKj8flavK//5tl8YgkV8=";
  };

  patches = [ ./hivex-syms.patch ];

  postPatch = ''
    substituteInPlace ocaml/Makefile.am \
        --replace '$(DESTDIR)$(OCAMLLIB)' '$(out)/lib/ocaml/${ocamlPackages.ocaml.version}/site-lib'
  '';

  strictDeps = true;
  nativeBuildInputs = [
    autoreconfHook
    makeWrapper
    perlPackages.perl
    pkg-config
  ]
  ++ (with ocamlPackages; [
    ocaml
    findlib
  ]);
  buildInputs = [
    bash
    libxml2
  ]
  ++ (with perlPackages; [
    perl
    IOStringy
  ])
  ++ lib.optionals stdenv.hostPlatform.isDarwin [ libintl ];

  enableParallelBuilding = true;

  postInstall = ''
    wrapProgram $out/bin/hivexget \
        --prefix "PATH" : "$out/bin"

    wrapProgram $out/bin/hivexregedit \
        --set PERL5LIB "$out/${perlPackages.perl.libPrefix}" \
        --prefix "PATH" : "$out/bin"

    wrapProgram $out/bin/hivexml \
        --prefix "PATH" : "$out/bin"
  '';

  doInstallCheck = stdenv.buildPlatform.canExecute stdenv.hostPlatform;

  installCheckPhase = ''
    runHook preInstallCheck

    test "$(PATH=/nonexistent "$out/bin/hivexget" images/special '\abcd_äöüß' 'abcd_äöüß')" = 0

    runHook postInstallCheck
  '';

  meta = {
    description = "Windows registry hive extraction library";
    license = lib.licenses.lgpl2Only;
    homepage = "https://github.com/libguestfs/hivex";
    maintainers = [ ];
    platforms = lib.platforms.unix;
  };
}

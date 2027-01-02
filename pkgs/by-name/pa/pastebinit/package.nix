{
  lib,
  stdenv,
  fetchFromGitHub,
  python3,
  libxslt,
  docbook-xsl-nons,
  installShellFiles,
  callPackage,
}:
stdenv.mkDerivation rec {
  version = "1.8.0";
  pname = "pastebinit";

  src = fetchFromGitHub {
    owner = "pastebinit";
    repo = "pastebinit";
    rev = version;
    hash = "sha256-+2vcpLueYUMrOJvSPo7Uxk3PWHR2MB0z1YtGeqJMsSM=";
  };

  patches = [
    ./use-drv-etc.patch
    # https://github.com/pastebinit/pastebinit/pull/19
    ./switch-default.patch
  ];

  nativeBuildInputs = [
    libxslt
    installShellFiles
  ];

  buildInputs = [
    (python3.withPackages (p: [ p.distro ]))
  ];

  buildPhase = ''
    xsltproc --nonet ${docbook-xsl-nons}/xml/xsl/docbook/manpages/docbook.xsl pastebinit.xml
  '';

  installPhase = ''
    mkdir -p $out/bin
    mkdir -p $out/etc
    cp -a pastebinit $out/bin
    cp -a utils/* $out/bin
    cp -a pastebin.d $out/etc
    substituteInPlace $out/bin/pastebinit --subst-var-by "etc" "$out/etc"
    installManPage pastebinit.1
  '';

  meta = {
    homepage = "https://stgraber.org/category/pastebinit/";
    description = "Software that lets you send anything you want directly to a pastebin from the command line";
    maintainers = with lib.maintainers; [
      raboof
      samuel-martineau
    ];
    license = lib.licenses.gpl2Plus;
    platforms = lib.platforms.linux ++ lib.platforms.darwin;
  };
}

{
  lib,
  fetchFromGitHub,
  perlPackages,
  autoreconfHook,
  perl,
  curl,
}:

perlPackages.buildPerlPackage rec {
  pname = "ddclient";
  version = "4.0.0";

  outputs = [ "out" ];

  src = fetchFromGitHub {
    owner = "ddclient";
    repo = "ddclient";
    rev = "v${version}";
    sha256 = "sha256-RCE24RKcW4EhicOTwgz5UE/gzqLxw+UNNk960vFx5Gs=";
  };

  postPatch = ''
    touch Makefile.PL
  '';

  nativeBuildInputs = [
    autoreconfHook
    curl
  ];

  buildInputs = [
    perl
  ];

  strictDeps = true;

  # Prevent ddclient from picking up build time perl which is implicitly added
  # by buildPerlPackage.
  configureFlags = [
    "--with-perl=${lib.getExe perl}"
  ];

  installPhase = ''
    runHook preInstall

    install -Dm755 ddclient $out/bin/ddclient
    install -Dm644 -t $out/share/doc/ddclient COP* README.* ChangeLog.md

    runHook postInstall
  '';

  # TODO: run upstream tests
  doCheck = false;

  __structuredAttrs = true;

  meta = {
    description = "Client for updating dynamic DNS service entries";
    homepage = "https://ddclient.net/";
    license = lib.licenses.gpl2Plus;
    platforms = lib.platforms.linux;
    maintainers = with lib.maintainers; [ bjornfor ];
    mainProgram = "ddclient";
  };
}

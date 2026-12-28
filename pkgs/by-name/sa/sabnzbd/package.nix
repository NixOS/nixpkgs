{
  lib,
  stdenv,
  coreutils,
  fetchFromGitHub,
  fetchpatch,
  fetchPypi,
  python3,
  unzip,
  unrar,
  _7zz,
  util-linux,
  makeWrapper,
  nixosTests,
}:

let
  sabctoolsVersion = "10.5.0";
  sabctoolsHash = "sha256-9j0+kY8Quz+4A+e4naw+Srh+KNbVGid4hrCov8M/msE=";

  pythonEnv = python3.withPackages (
    ps: with ps; [
      apprise
      babelfish
      cffi
      configobj
      cryptography
      ct3
      feedparser
      guessit
      hachoir
      httptools
      itsdangerous
      more-itertools
      notify2
      puremagic
      pycparser
      pysocks
      python-dateutil
      python-multipart
      rarfile
      rebulk
      # sabnzbd requires a specific version of sabctools
      (sabctools.overridePythonAttrs (_: {
        version = sabctoolsVersion;
        src = fetchPypi {
          pname = "sabctools";
          version = sabctoolsVersion;
          hash = sabctoolsHash;
        };
      }))
      six
      starlette
      uvicorn
    ]
  );
  path = lib.makeBinPath [
    coreutils
    unrar
    unzip
    _7zz
    util-linux
  ];
in
stdenv.mkDerivation rec {
  version = "5.2.0";
  pname = "sabnzbd";

  src = fetchFromGitHub {
    owner = "sabnzbd";
    repo = "sabnzbd";
    rev = version;
    hash = "sha256-sxVKMXoNXziylItl9kJ5aTveZbe6LjFs/62Y4N1ZEtY=";
  };

  patches = [
    # https://github.com/sabnzbd/sabnzbd/security/advisories/GHSA-xjqv-pjjv-q6xg
    (fetchpatch {
      url = "https://github.com/sabnzbd/sabnzbd/commit/d3c7434aebb7585b5639d5573326b4da4e8bc93a.patch";
      hash = "sha256-DGIOVbvfSq6AlHnFcC9Jb4NA+nAQ/BuOLGPEtZCzPWI=";
    })
  ];

  nativeBuildInputs = [ makeWrapper ];
  buildInputs = [ pythonEnv ];

  installPhase = ''
    runHook preInstall

    mkdir -p $out
    cp -R * $out/
    mkdir $out/bin
    echo "${pythonEnv}/bin/python $out/SABnzbd.py \$*" > $out/bin/sabnzbd
    chmod +x $out/bin/sabnzbd
    wrapProgram $out/bin/sabnzbd --set PATH ${path}

    runHook postInstall
  '';

  passthru = {
    tests.smoke-test = nixosTests.sabnzbd;
    updateScript = ./update.sh;
  };

  meta = {
    description = "Usenet NZB downloader, par2 repairer and auto extracting server";
    homepage = "https://sabnzbd.org";
    license = lib.licenses.gpl2Plus;
    platforms = lib.platforms.linux;
    maintainers = with lib.maintainers; [
      booxter
      jojosch
    ];
    mainProgram = "sabnzbd";
  };
}

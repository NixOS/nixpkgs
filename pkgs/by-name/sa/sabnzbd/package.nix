{
  lib,
  stdenv,
  coreutils,
  fetchFromGitHub,
  fetchpatch,
  fetchPypi,
  python3,
  par2cmdline-turbo,
  unzip,
  unrar,
  _7zz,
  util-linux,
  makeWrapper,
  nixosTests,
}:

let
  sabctoolsVersion = "9.6.3";
  sabctoolsHash = "sha256-+qzSDV7JER45yBMmyh5Jor4rJLlcE8KPguPnrBmMkSk=";

  pythonEnv = python3.withPackages (
    ps: with ps; [
      apprise
      babelfish
      cffi
      chardet
      cheroot
      cherrypy
      configobj
      cryptography
      ct3
      feedparser
      guessit
      hachoir
      jaraco-classes
      jaraco-collections
      jaraco-context
      jaraco-functools
      jaraco-text
      more-itertools
      notify2
      orjson
      portend
      puremagic
      pycparser
      pysocks
      python-dateutil
      pytz
      rarfile
      rebulk
      # sabnzbd requires a specific version of sabctools
      (sabctools.overridePythonAttrs (old: {
        version = sabctoolsVersion;
        src = fetchPypi {
          pname = "sabctools";
          version = sabctoolsVersion;
          hash = sabctoolsHash;
        };
        # sabctools switched to scikit-build-core in 9.7.0
        build-system = [ setuptools ];
      }))
      sabyenc3
      sgmllib3k
      six
      tempora
      zc-lockfile
    ]
  );
  path = lib.makeBinPath [
    coreutils
    par2cmdline-turbo
    unrar
    unzip
    _7zz
    util-linux
  ];
in
stdenv.mkDerivation rec {
  version = "5.1.3";
  pname = "sabnzbd";

  src = fetchFromGitHub {
    owner = "sabnzbd";
    repo = "sabnzbd";
    rev = version;
    hash = "sha256-Ya7AagLwupKmkeOWPbsQB/lWyl/7egTGbcxXqM5yY54=";
  };

  patches = [
    (fetchpatch {
      name = "GHSA-rpwc-qfxm-7h2v.patch";
      url = "https://github.com/sabnzbd/sabnzbd/commit/58c98ff93a3a84e89fcefbe3c48db52bc2b38332.patch";
      hash = "sha256-y/bnfI0qibhaK3We44QRIf0HEA78Ko2s+BwHud3mB+A=";
    })
    ./GHSA-rpwc-qfxm-7h2v-script-log.patch
    (fetchpatch {
      name = "GHSA-73q2-vw82-jr46.patch";
      url = "https://github.com/sabnzbd/sabnzbd/commit/f5552c94393c9ff10be2730ec5a66d61b9a1352a.patch";
      excludes = [ "tests/test_nzbobject.py" ];
      hash = "sha256-WJGmviB87tO+z+H8zy1BbncP+/pfJ3POE5UFmIDUet0=";
    })
    (fetchpatch {
      name = "GHSA-m524-v3qr-wf4r.patch";
      url = "https://github.com/sabnzbd/sabnzbd/commit/cf2be460d010c3898e8d51e87a42785326eba2fd.patch";
      includes = [ "sabnzbd/newsunpack.py" ];
      hash = "sha256-Sj5ducMhN9rW7U/AUv/U3XOnzqvCuxOeldxz3c+S2po=";
    })
    (fetchpatch {
      name = "restrict-nzb-metadata.patch";
      url = "https://github.com/sabnzbd/sabnzbd/commit/495297a8de8b760fdfb114321ebb4de698abd82d.patch";
      excludes = [ "tests/test_nzbobject.py" ];
      hash = "sha256-oQc9iYhP4B8OboXYUoqkFJrv+oW2s+VhfJ7A7Ja94FU=";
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
      jojosch
    ];
    mainProgram = "sabnzbd";
  };
}

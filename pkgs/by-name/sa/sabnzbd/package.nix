{
  lib,
  coreutils,
  fetchFromGitHub,
  fetchpatch,
  fetchPypi,
  python3Packages,
  unrar,
  _7zz,
  util-linux,
  makeWrapper,
  nixosTests,
}:

let
  sabctoolsVersion = "10.5.0";
  sabctoolsHash = "sha256-9j0+kY8Quz+4A+e4naw+Srh+KNbVGid4hrCov8M/msE=";

  path = lib.makeBinPath [
    coreutils
    unrar
    _7zz
    util-linux
  ];
in
python3Packages.buildPythonApplication rec {
  version = "5.2.0";
  pname = "sabnzbd";
  # Upstream's pyproject.toml only configures development tools.
  pyproject = false;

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

  dependencies = with python3Packages; [
    apprise
    babelfish
    certifi
    cffi
    charset-normalizer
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
    paho-mqtt
    puremagic
    pycparser
    pysocks
    python-dateutil
    python-multipart
    rarfile
    rebulk
    requests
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
  ];

  nativeCheckInputs = [
    unrar
    _7zz
  ]
  ++ (with python3Packages; [
    flaky
    lxml
    # The shared test helper imports Playwright even for tests without a browser.
    playwright
    pyfakefs
    pytestCheckHook
    pytest-asyncio
    pytest-httpserver
    pytest-mock
    pytest-xdist
    werkzeug
    xmltodict
  ]);

  disabledTestPaths = [
    # Imports Tavern during collection.
    "tests/test_functional_api.py"

    # Require a browser via pytest-playwright's page fixture.
    "tests/test_functional_config.py"
    "tests/test_functional_downloads.py"
    "tests/test_functional_sorting.py"
  ];

  disabledTests = [
    # Only these classes in test_functional_misc.py require the browser fixture.
    "TestDaemonizing"
    "TestQueueRepair"
    "TestShowLogging"

    # Fetch the live SABnzbd wiki or measure internet speed.
    "test_added_wiki_entries"
    "test_internet_speed"

    # Resolve or connect to public hosts in test_get_addrinfo.py.
    "test_google_"
    "test_ipv6_mapping"
    "test_ipv6_only"
    "test_nntp"
  ];

  preBuild = ''
    ${python3Packages.python.interpreter} tools/make_mo.py
  '';

  installPhase = ''
    runHook preInstall

    mkdir -p $out/bin $out/icons
    cp -R SABnzbd.py sabnzbd email interfaces locale $out/
    cp icons/*.svg $out/icons/
    cp -R COPYRIGHT.txt GPL2.txt GPL3.txt LICENSE.txt licenses $out/

    makeWrapper ${python3Packages.python.interpreter} $out/bin/sabnzbd \
      --add-flags "$out/SABnzbd.py" \
      --set PATH ${path}

    runHook postInstall
  '';

  # Keep the entry point next to its data files without wrapping importable modules.
  postFixup = ''
    buildPythonPath "$out"
    patchPythonScript "$out/SABnzbd.py"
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

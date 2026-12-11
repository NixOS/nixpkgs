{
  lib,
  python3,
  fetchFromGitHub,
  nixosTests,
  unstableGitUpdater,
}:
let
  python = python3.override {
    packageOverrides = final: prev: { };
  };
in
python.pkgs.buildPythonPackage (finalAttrs: {
  pname = "searxng";
<<<<<<< HEAD
<<<<<<< HEAD
  version = "0-unstable-2026-10-25";
=======
<<<<<<< HEAD
  version = "0-unstable-2026-10-25";
=======
  version = "0-unstable-2026-12-12";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
  version = "0-unstable-2026-12-12";
=======
  version = "0-unstable-2026-10-25";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
  pyproject = true;

  src = fetchFromGitHub {
    owner = "searxng";
    repo = "searxng";
<<<<<<< HEAD
<<<<<<< HEAD
    rev = "54ca1d9cfb08674f66261d7f351b063558dfcc62";
    hash = "sha256-Mc95iuzXuhyPZX4IPnNLjarLZ+exqE7pYOx77TdtT40=";
=======
<<<<<<< HEAD
    rev = "54ca1d9cfb08674f66261d7f351b063558dfcc62";
    hash = "sha256-Mc95iuzXuhyPZX4IPnNLjarLZ+exqE7pYOx77TdtT40=";
=======
    rev = "24d2ed53d4df3d2693700beae5c2db3a610e67e3";
    hash = "sha256-UUCYq7VbEhBKBByWzTl1n3OXbsS208/0ciJ2taPylYM=";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
    rev = "24d2ed53d4df3d2693700beae5c2db3a610e67e3";
    hash = "sha256-UUCYq7VbEhBKBByWzTl1n3OXbsS208/0ciJ2taPylYM=";
=======
    rev = "54ca1d9cfb08674f66261d7f351b063558dfcc62";
    hash = "sha256-Mc95iuzXuhyPZX4IPnNLjarLZ+exqE7pYOx77TdtT40=";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
  };

  postPatch = ''
    # some of them will be fixed with https://github.com/NixOS/nixpkgs/pull/554025
    sed -i requirements.txt \
<<<<<<< HEAD
<<<<<<< HEAD
=======
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
<<<<<<< HEAD
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
      -e 's/certifi==.*/certifi/' \
      -e 's/lxml==.*/lxml/' \
      -e 's/pygments==.*/pygments/' \
      -e 's/curl_cffi==.*/curl_cffi/' \
      -e 's/msgspec==.*/msgspec/' \
<<<<<<< HEAD
=======
=======
=======
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
      -e 's/babel==.*/babel/' \
      -e 's/certifi==.*/certifi/' \
      -e 's/curl_cffi==.*/curl_cffi/' \
      -e 's/lxml==.*/lxml/' \
      -e 's/markdown-it-py==.*/markdown-it-py/' \
      -e 's/msgspec==.*/msgspec/' \
      -e 's/pygments==.*/pygments/' \
      -e 's/python-dateutil==.*/python-dateutil/' \
<<<<<<< HEAD
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
=======
      -e 's/certifi==.*/certifi/' \
      -e 's/lxml==.*/lxml/' \
      -e 's/pygments==.*/pygments/' \
      -e 's/curl_cffi==.*/curl_cffi/' \
      -e 's/msgspec==.*/msgspec/' \
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
      -e 's/typer==.*/typer/'

    substituteInPlace requirements.txt \
      --replace-fail "==" ">="
  '';

  nativeBuildInputs = with python.pkgs; [ pythonRelaxDepsHook ];

  pythonRelaxDeps = true;

  preBuild =
    let
      versionString = lib.concatStringsSep "." (
        map (lib.removePrefix "0") (
          builtins.tail (lib.splitString "-" (lib.removePrefix "0-" finalAttrs.version))
        )
      );
      commitAbbrev = builtins.substring 0 8 finalAttrs.src.rev;
    in
    ''
      export SEARX_DEBUG="true";

      cat > searx/version_frozen.py <<EOF
      VERSION_STRING="${versionString}+${commitAbbrev}"
      VERSION_TAG="${versionString}+${commitAbbrev}"
      DOCKER_TAG="${versionString}-${commitAbbrev}"
      GIT_URL="https://github.com/searxng/searxng"
      GIT_BRANCH="master"
      EOF
    '';

  build-system = with python.pkgs; [ setuptools ];

  dependencies = with python.pkgs; [
    babel
    certifi
    cloudscraper
    curl-cffi
    flask
    flask-babel
    isodate
    jinja2
    lxml
    markdown-it-py
    msgspec
    pygments
    python-dateutil
    pyyaml
    typer
    typing-extensions
    valkey
    whitenoise
  ];

  # tests try to connect to network
  doCheck = false;

  postInstall = ''
    PYTHONPATH=${
      python.withPackages (_: finalAttrs.passthru.dependencies)
    }/${python.sitePackages} ${lib.getExe python.pkgs.pip} install --break-system-packages --dry-run --no-index -r requirements.txt

    # Create a symlink for easier access to static data
    mkdir -p $out/share
    ln -s ../${python.sitePackages}/searx/static $out/share/

    # copy config schema for the limiter
    cp searx/limiter.toml $out/${python.sitePackages}/searx/limiter.toml
  '';

  passthru = {
    tests = {
      searxng = nixosTests.searx;
    };
    updateScript = unstableGitUpdater { hardcodeZeroVersion = true; };
  };

  meta = {
    homepage = "https://github.com/searxng/searxng";
    description = "Fork of Searx, a privacy-respecting, hackable metasearch engine";
    license = lib.licenses.agpl3Plus;
    mainProgram = "searxng-run";
    maintainers = with lib.maintainers; [
      SuperSandro2000
      _999eagle
      rnhmjoj
    ];
  };
})

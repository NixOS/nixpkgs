{
  lib,
  buildPythonPackage,
  fetchFromGitHub,

  # build-system
  flit-core_3,
  installShellFiles,
  stdenv,
  buildPackages,
  python,

  # docs
  sphinx,
  sphinx-issues,

  # checks
  freezegun,
  git,
  mock,
  scripttest,
  virtualenv,
  pretend,
  proxy-py,
  pytestCheckHook,
  tomli-w,
  werkzeug,

  # coupled downstream dependencies
  pip-tools,

  # dependencies
  cachecontrol,
  certifi,
  distlib,
  distro,
  idna,
  msgpack,
  packaging,
  setuptools,
  standard-pkg-resources,
  platformdirs,
  pygments,
  pyproject-hooks,
  requests,
  resolvelib,
  rich,
  tomli,
  truststore,
  urllib3,
}:

let

  sphinxSupported = !sphinx.disabled;

  self = buildPythonPackage rec {
    pname = "pip";
    version = "26.2.2";
    pyproject = true;

    src = fetchFromGitHub {
      owner = "pypa";
      repo = "pip";
      tag = version;
      hash = "sha256-iH5O1kneYzoHpzbfgrJc/8gVr57CNX3/xpwel4ueNqE=";
    };

    patches = [
      ./vendor-fixes.patch
    ];

    postPatch = ''
      # Remove vendored Windows PE binaries
      # Note: These are unused but make the package unreproducible.
      find -type f -name '*.exe' -delete

      find src/pip/_vendor -mindepth 1 -maxdepth 1 -type d -exec rm -r "{}" ";"
      substituteInPlace src/pip/_vendor/__init__.py \
        --replace-fail "DEBUNDLED = False" "DEBUNDLED = True"
      substituteInPlace pyproject.toml \
        --replace-fail '"src/pip/_vendor/**/*COPYING*",' "" \
        --replace-fail '"src/pip/_vendor/**/*LICENSE*",' ""
    '';

    dependencies = [
      cachecontrol
      certifi
      distlib
      distro
      idna
      msgpack
      packaging
      setuptools
      standard-pkg-resources
      platformdirs
      pygments
      pyproject-hooks
      requests
      resolvelib
      rich
      tomli
      tomli-w
      truststore
      urllib3
    ];

    nativeBuildInputs = [
      flit-core_3
      installShellFiles
    ]
    ++ lib.optionals sphinxSupported [
      # docs
      sphinx
      sphinx-issues
    ];

    outputs = [
      "out"
    ]
    ++ lib.optionals sphinxSupported [
      "man"
    ];

    # pip uses a custom sphinx extension and unusual conf.py location, mimic the internal build rather than attempting
    # to fit sphinxHook see https://github.com/pypa/pip/blob/0778c1c153da7da457b56df55fb77cbba08dfb0c/noxfile.py#L129-L148
    postBuild = lib.optionalString sphinxSupported ''
      cd docs

      # remove references to sphinx extentions only required for html doc generation
      # sphinx.ext.intersphinx requires network connection or packaged object.inv files for python and pypug
      # sphinxcontrib.towncrier is not currently packaged
      for ext in sphinx.ext.intersphinx sphinx_copybutton sphinx_inline_tabs sphinxcontrib.towncrier myst_parser; do
        substituteInPlace html/conf.py --replace-fail '"'$ext'",' ""
      done

      PYTHONPATH=$src/src:$PYTHONPATH sphinx-build -v \
        -d build/doctrees/man \
        -c html \
        -d build/doctrees/man \
        -b man \
        man \
        build/man
      cd ..
    '';

    doCheck = false;

    nativeCheckInputs = [
      freezegun
      git
      mock
      scripttest
      virtualenv
      pretend
      pytestCheckHook
      proxy-py
      tomli-w
      werkzeug
    ];

    postInstall =
      let
        emulator = stdenv.hostPlatform.emulator buildPackages;
      in
      ''
        installManPage docs/build/man/*
      ''
      + lib.optionalString (stdenv.hostPlatform.emulatorAvailable buildPackages) ''
        installShellCompletion --cmd pip \
          --bash <(${emulator} ${python.interpreter} $out/bin/pip completion --bash --no-cache-dir) \
          --fish <(${emulator} ${python.interpreter} $out/bin/pip completion --fish --no-cache-dir) \
          --zsh <(${emulator} ${python.interpreter} $out/bin/pip completion --zsh --no-cache-dir)
      '';

    passthru.tests = {
      inherit pip-tools;
      pytest = self.overridePythonAttrs { doCheck = true; };
    };

    meta = {
      mainProgram = "pip";
      description = "PyPA recommended tool for installing Python packages";
      license = lib.licenses.mit;
      homepage = "https://pip.pypa.io/";
      changelog = "https://pip.pypa.io/en/stable/news/#v${lib.replaceStrings [ "." ] [ "-" ] version}";
    };
  };
in
self

{
  lib,
  stdenv,
  fetchFromGitLab,
  python3Packages,
  fetchPypi,
  apksigner,
  gradlew-fdroid,
  installShellFiles,
  withLibvirt ? false,
}:

let
  pythonPackages = python3Packages.overrideScope (
    _final: prev: {
      # Match Debian Trixie's version because ruamel.yaml output changes can break
      # `fdroid rewritemeta`.
      ruamel-yaml = prev.ruamel-yaml.overridePythonAttrs {
        version = "0.18.10";
        src = fetchPypi {
          pname = "ruamel.yaml";
          version = "0.18.10";
          hash = "sha256-IMhqsprCFT+ApCjhJUqK32htM4PfBEkFFMo7eaNi21g=";
        };
      };
    }
  );
in
pythonPackages.buildPythonApplication (finalAttrs: {
  pname = "fdroidserver";
  version = "2.4.6-unstable-2026-12-16";

  pyproject = true;

  src = fetchFromGitLab {
    owner = "fdroid";
    repo = "fdroidserver";
    rev = "08c94c9e0062da004b841727164a55301127d07b";
    hash = "sha256-BMh7bEEJ1bQWcgw0nPZTa+DxQgzeWQ/DS9xAm1w3hBA=";
  };

  pythonRemoveDeps = [
    "puremagic" # Only used as a fallback when magic is not installed
  ];

  postPatch = ''
    substituteInPlace fdroidserver/common.py \
      --replace-fail "FDROID_PATH = os.path.realpath(os.path.join(os.path.dirname(__file__), '..'))" "FDROID_PATH = '$out/bin'"
    substituteInPlace fdroidserver/build.py \
        --replace-fail "'git', 'rev-parse', 'HEAD'" \
                      "'echo', '${finalAttrs.src.rev or finalAttrs.version}'"
  '';

  preConfigure = ''
    ${pythonPackages.python.pythonOnBuildForHost.interpreter} setup.py compile_catalog
  '';

  postInstall = ''
    installShellCompletion --cmd fdroid \
      --bash completion/bash-completion
  '';

  postFixup = ''
    cp $src/fdroid $out/${pythonPackages.python.sitePackages}/
  '';

  nativeBuildInputs = [ installShellFiles ];

  build-system = with pythonPackages; [
    setuptools
    babel
  ];

  dependencies =
    with pythonPackages;
    [
      androguard
      asn1crypto
      defusedxml
      file-magic
      gitpython
      oscrypto
      paramiko
      pillow
      platformdirs
      progress
      python-vagrant
      pyyaml
      qrcode
      requests
      ruamel-yaml
      sdkmanager
      yamllint
    ]
    ++ lib.optional withLibvirt libvirt-python
    ++ lib.optionals stdenv.hostPlatform.isDarwin [
      biplist
      pycountry
    ];

  makeWrapperArgs = [
    "--prefix"
    "PATH"
    ":"
    "${lib.makeBinPath [
      apksigner
      gradlew-fdroid
    ]}"
  ];

  # no tests
  doCheck = false;

  pythonImportsCheck = [ "fdroidserver" ];

  meta = {
    homepage = "https://gitlab.com/fdroid/fdroidserver";
    changelog = "https://gitlab.com/fdroid/fdroidserver/-/blob/${finalAttrs.src.rev}/CHANGELOG.md";
    description = "Server and tools for F-Droid, the Free Software repository system for Android";
    license = lib.licenses.agpl3Plus;
    maintainers = with lib.maintainers; [
      linsui
      jugendhacker
      baksa
    ];
    mainProgram = "fdroid";
  };
})

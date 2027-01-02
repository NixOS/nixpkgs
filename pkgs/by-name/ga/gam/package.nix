{
  lib,
  stdenv,
  fetchFromGitHub,
  python3,
  yubikey-manager,
  nix-update-script,
  _experimental-update-script-combinators,
  versionCheckHook,
  writableTmpDirAsHomeHook,
}:

python3.pkgs.buildPythonApplication (finalAttrs: {
  pname = "gam";
  version = "7.57.03";
  pyproject = true;

  src = fetchFromGitHub {
    owner = "GAM-team";
    repo = "GAM";
    tag = "v${finalAttrs.version}";
    hash = "sha256-4gpk1ehrfdzxyMP5PGEkwdX46ZqXSdA7Dnt6DOHANG4=";
  };

  # Use certifi, which nixpkgs patches to use the system's or cacert's
  # certificates, instead of the bundled ones.
  #
  # Default to the XDG directories instead of ~/.gam.
  postPatch = ''
    rm src/gam/cacerts.pem
    substituteInPlace src/gam/__init__.py \
      --replace-fail "import base64" $'import base64\nimport certifi' \
      --replace-fail "os.path.join(GM.Globals[GM.GAM_PATH], GC.FN_CACERTS_PEM)" "certifi.where()" \
      --replace-fail "os.path.join(homePath, '.gam')" \
        "os.path.join(os.environ.get('XDG_CONFIG_HOME') or os.path.join(homePath, '.config'), 'gam')" \
      --replace-fail "os.path.join(GM.Globals[GM.GAM_CFG_PATH], 'gamcache')" \
        "os.path.join(os.environ.get('XDG_CACHE_HOME') or os.path.join(homePath, '.cache'), 'gam')" \
      --replace-fail "os.path.join(homePath, 'Downloads')" \
        "os.environ.get('XDG_DOWNLOAD_DIR') or os.path.join(homePath, 'Downloads')"
  '';

  build-system = [ python3.pkgs.hatchling ];

  # Upstream pins every dependency with ==.
  pythonRelaxDeps = true;

  dependencies =
    with python3.pkgs;
    [
      arrow
      certifi
      chardet
      cryptography
      filelock
      google-api-python-client
      google-auth
      google-auth-httplib2
      google-auth-oauthlib
      lxml
      finalAttrs.passthru.modern-httplib2
      passlib
      pathvalidate
      pysocks
      yubikey-manager
    ]
    ++ lib.optionals stdenv.hostPlatform.isLinux [
      distro
    ];

  nativeCheckInputs = [
    versionCheckHook
    writableTmpDirAsHomeHook
  ];

  # Unlike "version", this also checks that the certificate file exists.
  versionCheckProgramArg = "help";
  versionCheckKeepEnvironment = [ "HOME" ];

  pythonImportsCheck = [ "gam" ];

  # Python project is called gam7
  dontCheckPythonMetadata = true;

  passthru = {
    # Replacement for httplib2 that only gam uses.
    modern-httplib2 = python3.pkgs.callPackage ./modern-httplib2.nix { };

    updateScript = _experimental-update-script-combinators.sequence [
      (nix-update-script {
        # Only match releases, not alphas, which are tagged with a date.
        extraArgs = [ "--version-regex=^v([0-9.]+)$" ];
      })
      (nix-update-script { attrPath = "gam.modern-httplib2"; })
    ];
  };

  meta = {
    description = "Command line management for Google Workspace";
    mainProgram = "gam";
    homepage = "https://github.com/GAM-team/GAM/wiki";
    changelog = "https://github.com/GAM-team/GAM/releases/tag/v${finalAttrs.version}";
    license = lib.licenses.asl20;
    maintainers = with lib.maintainers; [ thanegill ];
  };

})

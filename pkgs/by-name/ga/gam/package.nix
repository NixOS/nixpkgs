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
  postPatch = ''
    rm src/gam/cacerts.pem
    substituteInPlace src/gam/__init__.py \
      --replace-fail "import base64" $'import base64\nimport certifi' \
      --replace-fail "os.path.join(GM.Globals[GM.GAM_PATH], GC.FN_CACERTS_PEM)" "certifi.where()"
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

  # Use XDG-ish dirs for configuration. These would otherwise be in the gam
  # package.
  #
  # Using --run as `makeWrapper` evaluates variables for --set and --set-default
  # at build time and then single quotes the vars in the wrapper, thus they
  # wouldn't get expanded. But using --run allows setting default vars that are
  # evaluated on run and not during build time.
  # Detailed on this page: https://github.com/GAM-team/GAM/wiki/gam.cfg
  makeWrapperArgs = [
    "--run"
    "export GAMCFGDIR=\"\${XDG_CONFIG_HOME:-$HOME/.config}/gam\""
    "--run"
    "export GAMUSERCONFIGDIR=\"\${XDG_CONFIG_HOME:-$HOME/.config}/gam\""
    "--run"
    "export GAMSITECONFIGDIR=\"\${XDG_CONFIG_HOME:-$HOME/.config}/gam\""
    "--run"
    "export GAMCACHEDIR=\"\${XDG_CACHE_HOME:-$HOME/.cache}/gam\""
    "--run"
    "export GAMDRIVEDIR=\"$PWD\""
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

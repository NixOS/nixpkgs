# Why not one buildPythonApplication: its wrapper prefixes PATH with the
# interpreter's and every dependency's bin/ and sets PYTHONNOUSERSITE, and
# Navigator's console hands its environment to the user's shell -- so `python3'
# typed there would be this package's bare interpreter, not the user's.  And
# the root helper (As root) is started as `sys.executable -I', which for such a
# wrapper is an interpreter without pyte, bidi... .  So Navigator is built as
# a library, put in a Python environment whose own interpreter carries it
# (permitUserSite: the environment then sets no variable at all), and `nav' is
# that interpreter run `-sP -m navigator', as the .deb's /usr/bin/nav is.
{
  lib,
  python3,
  fetchFromGitHub,
  stdenvNoCC,
  installShellFiles,
  runtimeShell,
  # The extras the other channels name as optional: on by default, since a
  # Nix user cannot pip-install them beside it later.
  withSftp ? true,
  withKeyring ? true,
  withImages ? true,
}:

let
  version = "0.0.5";

  unwrapped = python3.pkgs.buildPythonPackage {
    pname = "navigator-fm";
    inherit version;
    pyproject = true;

    src = fetchFromGitHub {
      owner = "yogsagot";
      repo = "navigator";
      tag = "v${version}";
      hash = "sha256-LQuB9UY22kHIRF00D4bCp+Fr+iwNLK5tahdF474uIYM=";
    };

    build-system = with python3.pkgs; [ setuptools ];

    dependencies =
      with python3.pkgs;
      [
        pyte
        pygments
        watchdog
        markdown-it-py
        python-bidi
        arabic-reshaper
        pyyaml
      ]
      ++ lib.optionals withSftp [ paramiko ]
      ++ lib.optionals withKeyring [ keyring ]
      ++ lib.optionals withImages [ pillow ];

    nativeCheckInputs = with python3.pkgs; [ pytestCheckHook ];

    # The whole suite takes many minutes; these cover what differs here from
    # the .deb, which carries python-bidi 0.4.2: nixpkgs' newer one, whose
    # pure-Python algorithm navkit runs.
    pytestFlags = [ "-oaddopts=" ];
    enabledTestPaths = [
      "tests/test_bidi.py"
      "tests/test_bidi_editor.py"
      "tests/test_graphemes.py"
      "tests/test_diff_window.py"
    ];

    pythonImportsCheck = [
      "navigator"
      "navkit"
      "navml"
      "bidi.algorithm"
    ];
  };

  env = python3.buildEnv.override {
    extraLibs = [ unwrapped ];
    permitUserSite = true;
  };
in
stdenvNoCC.mkDerivation {
  pname = "navigator-fm";
  inherit version;
  inherit (unwrapped) src;

  # What nixpkgs-vet asks of every new package.
  strictDeps = true;
  __structuredAttrs = true;

  nativeBuildInputs = [ installShellFiles ];

  dontConfigure = true;
  dontBuild = true;

  installPhase = ''
    runHook preInstall

    mkdir -p $out/bin
    cat > $out/bin/nav <<EOF
    #!${runtimeShell}
    exec ${env.interpreter} -sP -m navigator "\$@"
    EOF
    chmod +x $out/bin/nav

    install -Dm644 packaging/share/applications/org.navigatorfm.Navigator.desktop -t $out/share/applications
    install -Dm644 packaging/share/metainfo/org.navigatorfm.Navigator.metainfo.xml -t $out/share/metainfo
    install -Dm644 packaging/share/icons/hicolor/scalable/apps/org.navigatorfm.Navigator.svg \
      -t $out/share/icons/hicolor/scalable/apps
    installManPage packaging/share/man/nav.1

    runHook postInstall
  '';

  # Run from outside the source tree, which is what proves the assets
  # (themes, Help) are found through importlib.resources.
  doInstallCheck = true;
  installCheckPhase = ''
    runHook preInstallCheck
    cd "$TMPDIR"
    export HOME="$TMPDIR"
    # Captured first: grep -q leaving early would break nav's pipe, which
    # the builder's pipefail counts as a failure.
    version=$($out/bin/nav --version)
    themes=$($out/bin/nav --list-themes)
    grep -qF "from $NIX_STORE/" <<< "$version"
    grep -qx default <<< "$themes"
    runHook postInstallCheck
  '';

  passthru = {
    inherit unwrapped env;
  };

  meta = {
    description = "Recreation of the DOS Navigator two-panel file manager for terminals";
    homepage = "https://navigatorfm.org/";
    changelog = "https://github.com/yogsagot/navigator/releases/tag/v${version}";
    license = lib.licenses.mit;
    mainProgram = "nav";
    platforms = lib.platforms.linux;
    maintainers = with lib.maintainers; [ yogsagot ];
  };
}

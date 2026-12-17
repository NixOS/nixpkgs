{
  lib,
  stdenv,
  python3,
  groff,
  less,
  fetchFromGitHub,
  fetchpatch,
  installShellFiles,
  nix-update-script,
  versionCheckHook,
  addBinToPathHook,
  writableTmpDirAsHomeHook,
  cacert,
}:

let
  python = python3 // {
    pkgs = python3.pkgs.overrideScope (
      final: prev: {
        # https://github.com/NixOS/nixpkgs/issues/449266
        prompt-toolkit = prev.prompt-toolkit.overridePythonAttrs (prev: rec {
          version = "3.0.51";
          src = prev.src.override {
            tag = version;
            hash = "sha256-pNYmjAgnP9nK40VS/qvPR3g+809Yra2ISASWJDdQKrU=";
          };
        });

        # backends/build_system/utils.py cannot parse PEP 440 version
        # for python-dateutil 2.9.0.post0 (eg. post0)
        python-dateutil = prev.python-dateutil.overridePythonAttrs (prev: rec {
          pname = "python-dateutil";
          version = "2.8.2";
          src = fetchFromGitHub {
            owner = "dateutil";
            repo = "dateutil";
            tag = version;
            hash = "sha256-Mtmjk9ewNBubDUp3wYjhZdkCWqgFQdEJiHjn290es3A=";
          };
          dependencies = [ final.six ];
          patches = [
            # https://github.com/dateutil/dateutil/pull/1285
            (fetchpatch {
              url = "https://github.com/dateutil/dateutil/commit/f2293200747fb03d56c6c5997bfebeabe703576f.patch";
              relative = "src";
              hash = "sha256-BVEFGV/WGUz9H/8q+l62jnyN9VDnoSR71DdL+LIkb0o=";
            })
          ];
          postPatch = null;
        });
      }
    );
  };

in
python.pkgs.buildPythonApplication (finalAttrs: {
  pname = "awscli2";
  version = "2.39.4"; # N.B: if you change this, check if overrides are still up-to-date
  pyproject = true;

  src = fetchFromGitHub {
    owner = "aws";
    repo = "aws-cli";
    tag = finalAttrs.version;
    hash = "sha256-W4xFaXqU0OYPHeKSFOFqz5+X/BJwaakNJ2psZn9UWtw=";
  };

  postPatch = ''
    substituteInPlace pyproject.toml \
      --replace-fail 'flit_core>=3.7.1,<3.12.1' 'flit_core>=3.7.1' \
      --replace-fail 'awscrt==' 'awscrt>=' \
      --replace-fail 'distro>=1.5.0,<1.9.0' 'distro>=1.5.0' \
      --replace-fail 'docutils>=0.10,<0.20' 'docutils>=0.10' \
      --replace-fail 'jmespath>=0.7.1,<1.1.0' 'jmespath>=0.7.1' \
      --replace-fail 'prompt-toolkit>=3.0.24,<3.0.52' 'prompt-toolkit>=3.0.24' \
      --replace-fail 'ruamel_yaml>=0.15.0,<=0.19.1' 'ruamel_yaml>=0.15.0' \
      --replace-fail 'ruamel_yaml_clib>=0.2.0,<=0.2.15' 'ruamel_yaml_clib>=0.2.0' \
      --replace-fail 'urllib3>=1.25.4,<=2.6.3' 'urllib3>=1.25.4' \
      --replace-fail 'wcwidth<0.3.0' 'wcwidth>=0.3.0'

    substituteInPlace requirements-base.txt \
      --replace-fail "wheel==0.46.3" "wheel>=0.46.3"

    # Upstream needs pip to build and install dependencies and validates this
    # with a configure script, but we don't as we provide all of the packages
    # through PYTHONPATH
    sed -i '/pip>=/d' requirements/bootstrap.txt

    cp -v ${cacert}/etc/ssl/certs/ca-no-trust-rules-bundle.crt awscli/botocore/cacert.pem
    cat ${./system-ca-bundle.py} >> awscli/botocore/httpsession.py
  '';

  nativeBuildInputs = [
    installShellFiles
  ];

  build-system = with python.pkgs; [
    flit-core
  ];

  dependencies = with python.pkgs; [
    awscrt
    colorama
    distro
    docutils
    jmespath
    prompt-toolkit
    python-dateutil
    ruamel-yaml
    urllib3
  ];

  propagatedBuildInputs = [
    groff
    less
  ];

  # Prevent breakage when running in a Python environment: https://github.com/NixOS/nixpkgs/issues/47900
  makeWrapperArgs = [
    "--unset"
    "NIX_PYTHONPATH"
    "--unset"
    "PYTHONPATH"
  ];

  nativeCheckInputs = with python.pkgs; [
    addBinToPathHook
    jsonschema
    mock
    pytestCheckHook
    writableTmpDirAsHomeHook
  ];

  postInstall = ''
    cat > aws.zsh <<EOF
    #compdef aws
    autoload -U +X bashcompinit && bashcompinit
    complete -C $out/bin/aws_completer aws
    EOF

    installShellCompletion --cmd aws \
      --bash <(echo "complete -C $out/bin/aws_completer aws") \
      --zsh aws.zsh
  ''
  + lib.optionalString (!stdenv.hostPlatform.isWindows) ''
    rm $out/bin/aws.cmd
  '';

  # Propagating dependencies leaks them through $PYTHONPATH which causes issues
  # when used in nix-shell.
  postFixup = ''
    rm $out/nix-support/propagated-build-inputs
  '';

  # tests/unit/customizations/sso/test_utils.py uses sockets
  __darwinAllowLocalNetworking = true;

  pytestFlags = [
    "-Wignore::DeprecationWarning"
  ];

  disabledTestPaths = [
    "tests/dependencies"
    "tests/unit/botocore"

    # Integration tests require networking
    "tests/integration"

    # Needs localstub, a mock server that is not packaged
    "tests/blackbox"

    # Disable slow tests (only run unit tests)
    "tests/backends"
    "tests/functional"

    # missing localstub dependency
    "tests/blackbox"
  ];

  disabledTests = [
    # Requires networking (socket binding not possible in sandbox)
    "test_is_socket"
    "test_is_special_file_warning"

    # Creates an awscrt S3 client, which needs the system trust store
    "test_upper_bound_matches_what_awscrt_accepts"

    # Disable slow tests
    "test_details_disabled_for_choice_wo_details"

    # Fails to find CA bundle in test environment
    # RuntimeError: 1173 (AWS_IO_TLS_ERROR_DEFAULT_TRUST_STORE_NOT_FOUND): Default TLS trust store not found on this system. Trusted CA certificates must be installed, or "override default trust store" must be used while creating the TLS context.
    "test_upper_bound_matches_what_awscrt_accepts"
  ];

  preCheck = ''
    export SSL_CERT_FILE="${cacert}/etc/ssl/certs/ca-no-trust-rules-bundle.crt"
  '';

  pythonImportsCheck = [
    "awscli"
  ];

  passthru = {
    python = python; # for aws_shell
    updateScript = nix-update-script {
      # Excludes 1.x versions from the Github tags list
      extraArgs = [
        "--version-regex"
        "^(2\\..*)"
      ];
    };
  };

  nativeInstallCheckInputs = [ versionCheckHook ];
  doInstallCheck = true;

  # the Python project is called awscli, not awscli2
  dontCheckPythonMetadata = true;

  meta = {
    description = "Unified tool to manage your AWS services (AWS CLI v2)";
    homepage = "https://aws.amazon.com/cli/";
    changelog = "https://github.com/aws/aws-cli/blob/${finalAttrs.version}/CHANGELOG.rst";
    license = lib.licenses.asl20;
    maintainers = with lib.maintainers; [
      davegallant
      devusb
      anthonyroussel
    ];
    mainProgram = "aws";
  };
})

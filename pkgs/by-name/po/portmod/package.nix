{
  lib,
  stdenv,
  fetchFromGitLab,
  _experimental-update-script-combinators,
  bubblewrap,
  cacert,
  cargo,
  cctools,
  git,
  gitUpdater,
  imagemagick,
  installShellFiles,
  nix-update-script,
  openmw,
  pkg-config,
  python3Packages,
  rustPlatform,
  rustc,
  tes3cmd,
  tr-patcher,
  versionCheckHook,
  writableTmpDirAsHomeHook,
  zstd,
}:

python3Packages.buildPythonApplication (finalAttrs: {
  pname = "portmod";
  version = "2.9.3";
  pyproject = true;

  src = fetchFromGitLab {
    owner = "portmod";
    repo = "portmod";
    tag = "v${finalAttrs.version}";
    hash = "sha256-H5Y+oSGiPFLOUORVsI6xW7P4REA6oGYKNqxBp5BLgGQ=";
  };

  # let sandboxed pybuilds read the Nix store, where python and its libraries live
  postPatch = ''
    substituteInPlace portmod/execute.py \
      --replace-fail '"/opt",' '"/opt", "/nix/store",'

    substituteInPlace doc/conf.py \
      --replace-fail 'man_make_section_directory = True' 'man_make_section_directory = False'
  '';

  nativeBuildInputs = [
    cargo
    installShellFiles
    pkg-config
    rustPlatform.cargoSetupHook
    rustc
  ]
  ++ (with python3Packages; [
    argcomplete
    autodocsumm
    sphinx-argparse
    sphinx-autodoc-typehints
    sphinxHook
    sphinxcontrib-apidoc
  ]);

  buildInputs = [ zstd ];

  # The tests run portmod's sandbox (sandbox-exec on darwin), which cannot run inside the Nix build sandbox there
  doCheck = !stdenv.hostPlatform.isDarwin;

  nativeCheckInputs = [
    bubblewrap
    git
    python3Packages.pytestCheckHook
    versionCheckHook
    writableTmpDirAsHomeHook
  ];

  postInstall = ''
    rm $out/bin/portmod-gui
    cp $out/${python3Packages.python.sitePackages}/portmodlib/portmod*.so portmodlib/

    installShellCompletion --cmd portmod \
      --bash <(register-python-argcomplete portmod --shell bash) \
      --fish <(register-python-argcomplete portmod --shell fish) \
      --zsh <(register-python-argcomplete portmod --shell zsh)
  '';

  build-system = with python3Packages; [
    setuptools
    setuptools-rust
    setuptools-scm
  ];

  cargoDeps = rustPlatform.fetchCargoVendor {
    inherit (finalAttrs) pname version src;
    hash = "sha256-WT1jn0j47SgCorrR5Rak16nkqF56YuYpLYW2/xZkNfk=";
  };

  dependencies = with python3Packages; [
    argcomplete
    chardet
    colorama
    fasteners
    gitpython
    packaging
    patool
    progressbar2
    python-sat
    redbaron
    requests
    restrictedpython
  ];

  makeWrapperArgs = [
    "--set-default"
    "GIT_SSL_CAINFO"
    "${cacert}/etc/ssl/certs/ca-bundle.crt"
    "--prefix"
    "PATH"
    ":"
    (lib.makeBinPath (
      [
        git
        imagemagick
        openmw
        tes3cmd
        tr-patcher
      ]
      ++ lib.optionals stdenv.hostPlatform.isLinux [ bubblewrap ]
      # portmod runs otool to find the libraries the sandbox must allow
      ++ lib.optionals stdenv.hostPlatform.isDarwin [ cctools ]
    ))
  ]
  # openmw-mods only looks for /Applications/OpenMW.app on darwin
  ++ lib.optionals stdenv.hostPlatform.isDarwin [
    "--set-default"
    "OPENMW_VERSION_FILE"
    "${openmw}/Applications/OpenMW.app/Contents/Resources/resources/version"
  ]
  ++ lib.optionals stdenv.hostPlatform.isLinux [
    "--set-default"
    "OPENMW_VERSION_FILE"
    "${openmw}/share/openmw/resources/version"
  ];

  pythonImportsCheck = [
    "portmod"
    "portmodlib.portmod"
  ];

  sphinxBuilders = [ "man" ];

  passthru.updateScript = _experimental-update-script-combinators.sequence [
    (gitUpdater { rev-prefix = "v"; }).command
    (nix-update-script { extraArgs = [ "--version=skip" ]; })
  ];

  meta = {
    description = "Mod manager for openMW based on portage";
    homepage = "https://gitlab.com/portmod/portmod";
    changelog = "https://gitlab.com/portmod/portmod/-/blob/${finalAttrs.src.tag}/CHANGELOG.md";
    license = lib.licenses.gpl3Only;
    maintainers = with lib.maintainers; [ marius851000 ];
    platforms = lib.platforms.linux ++ lib.platforms.darwin;
    mainProgram = "portmod";
  };
})

{
  lib,
  bubblewrap,
  cacert,
  cctools,
  fetchFromGitLab,
  git,
  imagemagick,
  openmw,
  pkg-config,
  python3Packages,
  rustPlatform,
  stdenv,
  tes3cmd,
  tr-patcher,
  zstd,
}:

let
  version = "2.9.2";

  src = fetchFromGitLab {
    owner = "portmod";
    repo = "Portmod";
    tag = "v${version}";
    hash = "sha256-/cO+NrGJwHj0S6Ubo8uXaIx/Qw+6V71mhLPLYIcscZI=";
  };

  portmod-rust = rustPlatform.buildRustPackage {
    inherit src version;
    pname = "portmod-rust";

    cargoHash = "sha256-WT1jn0j47SgCorrR5Rak16nkqF56YuYpLYW2/xZkNfk=";

    nativeBuildInputs = [
      pkg-config
      python3Packages.python
    ];

    buildInputs = [ zstd ];

    # PyO3 extension modules resolve Python symbols at load time
    env.RUSTFLAGS = lib.optionalString stdenv.hostPlatform.isDarwin "-C link-arg=-undefined -C link-arg=dynamic_lookup";

    doCheck = false;
  };

  bin-programs = [
    git
    python3Packages.virtualenv
    tr-patcher
    tes3cmd
    imagemagick
    openmw
  ]
  ++ lib.optionals stdenv.hostPlatform.isLinux [ bubblewrap ]
  # portmod runs otool to find the libraries the sandbox must allow
  ++ lib.optionals stdenv.hostPlatform.isDarwin [ cctools ];

in
python3Packages.buildPythonApplication {
  inherit src version;

  pname = "portmod";
  pyproject = true;

  # build the rust library independently
  prePatch = ''
    substituteInPlace setup.py \
      --replace "from setuptools_rust import Binding, RustExtension, Strip" "" \
      --replace "RustExtension(\"portmodlib.portmod\", binding=Binding.PyO3, strip=Strip.Debug)" ""

    substituteInPlace pyproject.toml \
      --replace '"setuptools-rust"' ""
  '';

  # let sandboxed pybuilds read the Nix store, where python and its libraries live
  postPatch = ''
    substituteInPlace portmod/execute.py \
      --replace-fail '"/opt",' '"/opt", "/nix/store",'
  '';

  nativeBuildInputs = with python3Packages; [
    setuptools
    wheel
  ];

  propagatedBuildInputs = with python3Packages; [
    setuptools-scm
    setuptools
    requests
    chardet
    colorama
    deprecated
    restrictedpython
    appdirs
    gitpython
    progressbar2
    python-sat
    redbaron
    patool
    packaging
    fasteners
  ];

  nativeCheckInputs =
    with python3Packages;
    [
      pytestCheckHook
    ]
    ++ bin-programs;

  # The tests run portmod's sandbox (sandbox-exec on darwin), which cannot run inside the Nix build sandbox there
  doCheck = !stdenv.hostPlatform.isDarwin;

  preCheck = ''
    cp ${portmod-rust}/lib/libportmod${stdenv.hostPlatform.extensions.sharedLibrary} portmodlib/portmod.so
    export HOME=$(mktemp -d)
  '';

  pythonImportsCheck = [
    "portmod"
    "portmodlib.portmod"
  ];

  # some test require network access
  disabledTests = [
    "test_masters_esp"
    "test_logging"
    "test_execute_network_permissions"
    "test_execute_permissions_bleed"
    "test_git"
    "test_sync"
    "test_manifest"
    "test_add_repo"
    "test_init_prefix_interactive"
    "test_scan_sources"
    "test_unpack"
  ];

  # for some reason, installPhase doesn't copy the compiled binary
  postInstall = ''
    cp ${portmod-rust}/lib/libportmod${stdenv.hostPlatform.extensions.sharedLibrary} $out/${python3Packages.python.sitePackages}/portmodlib/portmod.so

    makeWrapperArgs+=("--prefix" "GIT_SSL_CAINFO" ":" "${cacert}/etc/ssl/certs/ca-bundle.crt" \
      "--prefix" "PATH" ":" "${lib.makeBinPath bin-programs}")
  ''
  # openmw-mods only looks for /Applications/OpenMW.app on darwin
  + lib.optionalString stdenv.hostPlatform.isDarwin ''
    makeWrapperArgs+=("--set-default" "OPENMW_VERSION_FILE" "${openmw}/Applications/OpenMW.app/Contents/Resources/resources/version")
  '';

  meta = {
    description = "Mod manager for openMW based on portage";
    homepage = "https://gitlab.com/portmod/portmod";
    license = lib.licenses.gpl3Only;
    maintainers = with lib.maintainers; [ marius851000 ];
  };
}

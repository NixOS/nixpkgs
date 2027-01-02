{
  lib,
  angr-data,
  archinfo,
  buildPythonPackage,
  cachetools,
  callPackage,
  capstone,
  cargo,
  cffi,
  cle,
  cmake,
  cxxheaderparser,
  fastmcp,
  fetchFromGitHub,
  gitpython,
  grpcio-tools,
  keystone-engine,
  lmdb,
  mcp,
  msgspec,
  mulpyplexer,
  nanobind_3,
  networkx,
  ninja,
  opentelemetry-api,
  platformdirs,
  protobuf,
  psutil,
  pycparser,
  pydantic-ai-slim,
  pydemumble,
  pypcode,
  pyvex,
  python,
  rich,
  runCommandCC,
  rustc,
  rustPlatform,
  scikit-build-core,
  setuptools,
  setuptools-rust,
  sortedcontainers,
  sqlalchemy,
  sympy,
  typing-extensions,
  unicorn,
  z3-solver,
}:

buildPythonPackage (finalAttrs: {
  pname = "angr";
  # Keep angr-management, angr, archinfo, cle, and pyvex in sync.
  version = "10.0.10";
  pyproject = true;

  src = fetchFromGitHub {
    owner = "angr";
    repo = "angr";
    tag = "v${finalAttrs.version}";
    hash = "sha256-7cAD0b06S/QtKEJDAdNaADjDhTRxdrRMDqq1dIbILLo=";
  };

  cargoDeps = rustPlatform.fetchCargoVendor {
    inherit (finalAttrs) src pname version;
    hash = "sha256-yv4pGGIh8HimaD2hHU5/u6GNtJPIVd7X228EL5uvy9Y=";
  };

  pythonRelaxDeps = [
    "cxxheaderparser"
    "lmdb"
    "pypcode"
    "z3-solver"
  ];

  postPatch = ''
    # Nix supplies the build dependency; keep the runtime requirement.
    sed -i '/^\[build-system\]/,/^\[/{ /"z3-solver/d; }' pyproject.toml

    # cxxheaderparser 1.x represents member-function pointers using Pointer.
    substituteInPlace angr/sim_type.py \
      --replace-fail 'cxxheaderparser.types.MemberPointer' \
        'getattr(cxxheaderparser.types, "MemberPointer", cxxheaderparser.types.Pointer)'
  '';

  dontUseCmakeConfigure = true;

  build-system = [
    grpcio-tools
    nanobind_3
    protobuf
    pyvex
    scikit-build-core
    setuptools
    setuptools-rust
    z3-solver
  ];

  nativeBuildInputs = [
    rustPlatform.cargoSetupHook
    cargo
    cmake
    ninja
    rustc
  ];

  env.Z3_SYS_Z3_VERSION = z3-solver.version;

  dependencies = [
    angr-data
    archinfo
    cachetools
    capstone
    cffi
    cle
    cxxheaderparser
    gitpython
    lmdb
    msgspec
    mulpyplexer
    networkx
    platformdirs
    protobuf
    psutil
    pycparser
    pydemumble
    pypcode
    pyvex
    rich
    sortedcontainers
    sympy
    typing-extensions
    z3-solver
  ];

  optional-dependencies = {
    angrdb = [ sqlalchemy ];
    keystone = [ keystone-engine ];
    llm = [
      fastmcp
      mcp
      pydantic-ai-slim
    ];
    telemetry = [ opentelemetry-api ];
    unicorn = [ unicorn ];
  };

  # The full upstream suite requires large external fixtures and optional dependencies.
  doCheck = false;

  pythonImportsCheck = [
    "angr"
    "archinfo"
    "cle"
    "pypcode"
    "pyvex"
  ];

  passthru.updateScript = {
    command = [ (lib.getExe (callPackage ./update.nix { })) ];
    supportedFeatures = [ "commit" ];
  };

  passthru.tests.smoke =
    runCommandCC "angr-smoke-test"
      {
        nativeBuildInputs = [
          (python.withPackages (_: [
            finalAttrs.finalPackage
            sqlalchemy
            unicorn
          ]))
        ];
      }
      ''
        cc -O1 ${./tests/fixture.c} -o fixture
        python -P ${./tests/smoke.py} "$PWD/fixture" ${finalAttrs.version}
        touch "$out"
      '';

  meta = {
    description = "Powerful and user-friendly binary analysis platform";
    homepage = "https://angr.io/";
    license = lib.licenses.bsd2;
    maintainers = with lib.maintainers; [
      connornelson
      fab
      MishowHD
    ];
  };
})

{
  lib,
  buildPythonPackage,
  fetchFromGitHub,
  pythonOlder,
  poetry-core,
  setuptools,
  cython,
  ciso8601,
  tzdata,
  lz4,
  tzlocal,
  zstd,
  clickhouse-cityhash,
  stdenv,
  nix-update-script,
  nixosTests,
}:

buildPythonPackage (finalAttrs: {
  pname = "asynch";
<<<<<<< HEAD
<<<<<<< HEAD
  version = "0.4.0";
=======
<<<<<<< HEAD
  version = "0.4.0";
=======
  version = "0.4.1";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
  version = "0.4.1";
=======
  version = "0.4.0";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
  pyproject = true;

  src = fetchFromGitHub {
    owner = "long2ice";
    repo = "asynch";
    tag = "v${finalAttrs.version}";
<<<<<<< HEAD
<<<<<<< HEAD
    hash = "sha256-iLhhk7EiNHMVzxlw7HWjS00GwZ8cRXPz3jih1edWde4=";
=======
<<<<<<< HEAD
    hash = "sha256-iLhhk7EiNHMVzxlw7HWjS00GwZ8cRXPz3jih1edWde4=";
=======
    hash = "sha256-WY3pmgZU5FmdUYgCKX21d2faa8cyBY2ZntNBkuhTjIY=";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
    hash = "sha256-WY3pmgZU5FmdUYgCKX21d2faa8cyBY2ZntNBkuhTjIY=";
=======
    hash = "sha256-iLhhk7EiNHMVzxlw7HWjS00GwZ8cRXPz3jih1edWde4=";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
  };

  disabled = pythonOlder "3.11";

  build-system = [
    poetry-core
    setuptools
    cython
  ];

  dependencies = [
    ciso8601
    tzlocal
  ]
  ++ lib.optionals (stdenv.hostPlatform.isWindows) [
    tzdata
  ];

  optional-dependencies = {
    compression = [
      clickhouse-cityhash
      lz4
    ]
    ++ lib.optionals (pythonOlder "3.14") [
      zstd
    ];
  };

  pythonImportsCheck = [
    "asynch"
  ];

  passthru = {
    updateScript = nix-update-script { };
    tests = {
      inherit (nixosTests) asynch;
    };
  };

  meta = {
    description = "Asyncio driver for ClickHouse with native TCP support";
    homepage = "https://github.com/long2ice/asynch";
    license = lib.licenses.asl20;
    maintainers = with lib.maintainers; [
      jlesquembre
      joaosreis
    ];
  };
})

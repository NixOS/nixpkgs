{
  lib,
  stdenv,
  buildPythonPackage,
  fetchFromGitHub,
  cargo,
  rustc,
  rustPlatform,
  cffi,
  libiconv,
}:

buildPythonPackage (finalAttrs: {
  pname = "firedrake-rtree";
  version = "2026.3.0";
  pyproject = true;

  src = fetchFromGitHub {
    owner = "firedrakeproject";
    repo = "firedrake-rtree";
    tag = finalAttrs.version;
    hash = "sha256-kJHErl+hx4hSJ0RiEsp+7DU8WdaSNyPoHUfeMExUCTE=";
  };

  # Avoid top-level site-packages collisions with LICENSE and README.md
  postPatch = ''
    substituteInPlace pyproject.toml \
      --replace-fail 'format = ["sdist", "wheel"]' 'format = ["sdist"]'
  '';

  cargoDeps = rustPlatform.fetchCargoVendor {
    inherit (finalAttrs) pname version src;
    hash = "sha256-cnYHSiB3mNWPm/+ASlU2Htz9g3YT1INM3ecjyjo1E8s=";
  };

  nativeBuildInputs = [
    cargo
    rustc
    rustPlatform.cargoSetupHook
    rustPlatform.maturinBuildHook
  ];

  build-system = [
    cffi
  ];

  buildInputs = lib.optionals stdenv.hostPlatform.isDarwin [
    libiconv
  ];

  dependencies = [
    cffi
  ];

  pythonImportsCheck = [
    "firedrake_rtree"
  ];

  meta = {
    description = "C API for spatial indexing using interval trees and R-trees";
    homepage = "https://github.com/firedrakeproject/firedrake-rtree";
    changelog = "https://github.com/firedrakeproject/firedrake-rtree/releases/tag/${finalAttrs.version}";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [ qbisi ];
  };
})

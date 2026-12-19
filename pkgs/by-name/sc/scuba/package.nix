{
  lib,
  fetchFromGitHub,
  python3Packages,
  runCommand,
  pkgsStatic,
}:
python3Packages.buildPythonPackage (finalAttrs: {
  pname = "scuba";
  version = "2.14.2";

  pyproject = true;

  src = fetchFromGitHub {
    owner = "JonathonReinhart";
    repo = "scuba";
    tag = "v${finalAttrs.version}";
    hash = "sha256-kYr7JyrwDDMJkazZ1cMZNkLo19stnOtc/gSp3nRWAuU=";
  };

  build-system = with python3Packages; [
    setuptools
  ];

  dependencies = with python3Packages; [
    argcomplete
    pyyaml
  ];

  postPatch = ''
    # Version detection fails
    # Patch in the version instead
    substituteInPlace scuba/version.py \
      --replace-fail "__version__ = get_version()" "__version__ = \"${finalAttrs.version}\""

    # Disable calling cargo through the make file
    # scubainit has already been built
    substituteInPlace setup.py \
      --replace-fail "check_call([\"make\"])" "pass"
  '';

  passthru.bundled =
    let
      # This must be built statically because scuba will execute unknown docker environments
      # This cannot be on the Hydra eval path.
      scubainit = pkgsStatic.rustPlatform.buildRustPackage {
        pname = "scubainit";
        inherit (finalAttrs) src version;

        sourceRoot = "${finalAttrs.src.name}/scubainit";

        cargoHash = "sha256-YUYo2B5hzzmDeNiWUC+198Qbz+JPgUJfpAqyPWAXTRA=";
      };

      sitePath = python3Packages.python.sitePackages;
    in
    runCommand "scuba-bundle" { inherit (finalAttrs) meta; } ''
      cp --reflink=auto -r -- "${finalAttrs.finalPackage}" "$out"
      chmod -R u+w -- "$out"

      cp --reflink=auto -- "${scubainit}/bin/scubainit" "$out/${sitePath}/scuba/scubainit"
    '';

  meta = {
    description = "Simple Container-Utilizing Build Apparatus";
    homepage = "https://github.com/JonathonReinhart/scuba";
    changelog = "https://github.com/JonathonReinhart/scuba/releases/tag/${finalAttrs.src.tag}";
    license = lib.licenses.mit;
    platforms = lib.platforms.linux;
    maintainers = with lib.maintainers; [ tbaldwin ];
    mainProgram = "scuba";
  };
})

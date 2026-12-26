{
  lib,
  callPackage,
  installShellFiles,
  mkShell,
  nix,
  python3,
  python3Packages,
  runCommand,
  scdoc,
  withShellFiles ? true,
  # passthru.tests
  nixosTests,
}:
python3Packages.buildPythonApplication rec {
  pname = "nixos-rebuild";
  version = lib.trivial.release;
  src = ./src;
  pyproject = true;

  build-system = with python3Packages; [
    setuptools
  ];

  nativeBuildInputs = lib.optionals withShellFiles [
    installShellFiles
    python3Packages.shtab
    scdoc
  ];

  propagatedBuildInputs = [
    # The binary will be included in the wrapper for Python.
    (lib.getBin nix)
  ];

  postPatch = ''
    substituteInPlace nixos_rebuild/constants.py \
      --subst-var-by withShellFiles ${lib.boolToString withShellFiles}
  '';

  postInstall = lib.optionalString withShellFiles ''
    scdoc < ${./nixos-rebuild.8.scd} > nixos-rebuild.8
    installManPage nixos-rebuild.8

    installShellCompletion --cmd nixos-rebuild \
      --bash <(shtab --shell bash nixos_rebuild.get_main_parser) \
      --fish <(shtab --shell fish nixos_rebuild.get_main_parser) \
      --zsh <(shtab --shell zsh nixos_rebuild.get_main_parser)
  '';

  nativeCheckInputs = with python3Packages; [
    pytestCheckHook
  ];

  pytestFlags = [ "-vv" ];

  passthru =
    let
      python-with-pkgs = python3.withPackages (
        ps: with ps; [
          pytest
          # this is to help development (e.g.: better diffs) inside devShell
          # only; do not use its helpers like `mocker`
          pytest-mock
          ruff
          ty
        ]
      );
    in
    {
      devShell = mkShell {
        packages = [ python-with-pkgs ];
        shellHook = ''
          cd pkgs/by-name/ni/nixos-rebuild/src || true
        '';
      };

      tests = {
        inherit (nixosTests)
          # FIXME: this test is disabled since it times out in @ofborg
          # nixos-rebuild-install-bootloader
          nixos-rebuild-specialisations
          nixos-rebuild-store-path
          nixos-rebuild-target-host
          ;
        repl = callPackage ./tests/repl.nix { };
        # NOTE: this is a passthru test rather than a build-time test because we
        # want to keep the build closures small
        linters = runCommand "${pname}-linters" { nativeBuildInputs = [ python-with-pkgs ]; } ''
          export RUFF_CACHE_DIR="$(mktemp -d)"

          pushd ${src}
          echo -e "\x1b[32m## run ty\x1b[0m"
          ty check --error-on-warning .
          echo -e "\x1b[32m## run ruff\x1b[0m"
          ruff check .
          echo -e "\x1b[32m## run ruff format\x1b[0m"
          ruff format --check .
          popd

          touch $out
        '';
      };
    };

  # complains about version which we really don't care about
  dontCheckPythonMetadata = true;

  meta = {
    description = "Rebuild your NixOS configuration and switch to it, on local hosts and remote";
    homepage = "https://github.com/NixOS/nixpkgs/tree/master/pkgs/by-name/ni/nixos-rebuild";
    license = lib.licenses.mit;
    maintainers = [ ];
    teams = [ lib.teams.nixos-rebuild ];
    mainProgram = "nixos-rebuild";
  };
}

{
  lib,
  buildPythonPackage,
  fetchFromGitHub,
  hatchling,
  typing-extensions,
  pytestCheckHook,
  pytest-cov-stub,
  writeShellScript,
  gh,
  common-updater-scripts,
}:
buildPythonPackage (finalAttrs: {
  pname = "typed-argparse";
  # Latest released version being 0.3.1 based on the release listed at PyPI,
  # which is linked from a badge on the project homepage.
  # https://pypi.org/project/typed-argparse/
  # https://typed-argparse.github.io/typed-argparse/
  version = "0.3.1-unstable-2026-10-27";

  pyproject = true;

  src = fetchFromGitHub {
    owner = "typed-argparse";
    repo = "typed-argparse";
    rev = "ab4fd98dea5bf7a775a94cb09dc9c620ff6ae678";
    hash = "sha256-YbRPCnuwhvQlBilZ2XQMo2V3Nb+1sFhl4UReF6UWUQk=";
  };

  build-system = [ hatchling ];

  dependencies = [ typing-extensions ];

  # Upstream wants hatchling at exactly 1.32.0, while Nixpkgs is (at time of
  # writing) on 1.33.0 and seems to build this package without any problems.
  postPatch = ''
    substituteInPlace pyproject.toml \
        --replace-fail "'hatchling==1.32.0'" "'hatchling>=1.32.0'"
  '';

  nativeCheckInputs = [
    pytestCheckHook
    pytest-cov-stub
  ];

  pythonImportsCheck = [ "typed_argparse" ];

  passthru.updateScript =
    let
      runtimeInputs = [
        gh
        common-updater-scripts
      ];
    in
    writeShellScript "update-typed-argparse.sh" ''
      set -euo pipefail

      export PATH="''${PATH:+"$PATH":}"${lib.makeBinPath runtimeInputs}

      ${lib.toShellVars {
        inherit (finalAttrs.src) owner repo rev;
        inherit (finalAttrs) version;
      }}

      gh_metadata_eval="$(
          gh api -X GET -f per_page=1 repos/"$owner"/"$repo"/commits \
              --jq '.[] | @sh "new_rev=\(.sha) commit_timestamp=\(.commit.committer.date)"'
      )"
      eval "$gh_metadata_eval"

      if [[ "$rev" != "$new_rev" ]]; then
          new_version="''${version%-unstable-*}"-unstable-"''${commit_timestamp%T*}"
          update-source-version \
              "$UPDATE_NIX_ATTR_PATH" \
              "$new_version" \
              --rev="$new_rev" \
              --print-changes
      fi
    '';

  meta = {
    description = "Type-safe Python argument parsing";
    homepage = "https://typed-argparse.github.io/typed-argparse/";
    license = lib.licenses.mit;
    maintainers = [ lib.maintainers.me-and ];
  };
})

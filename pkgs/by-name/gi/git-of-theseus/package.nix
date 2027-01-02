{
  common-updater-scripts,
  git,
  gnugrep,
  gnused,
  python3Packages,
  fetchFromGitHub,
  lib,
  writeShellApplication,
}:
python3Packages.buildPythonApplication (finalAttrs: {
  pname = "git-of-theseus";
  version = "0.3.4";
  pyproject = true;

  src = fetchFromGitHub {
    owner = "erikbern";
    repo = "git-of-theseus";
    rev = "961bda027ffa9fcd8bbe99d5b8809cc0eaa86464";
    hash = "sha256-FZXLJbximJWrDyuRril6whlOYWppGLns3k8sDNRmOuI=";
  };

  build-system = [
    python3Packages.setuptools
  ];

  dependencies = with python3Packages; [
    gitpython
    matplotlib
    numpy
    progressbar2
    pygments
    scipy
    tqdm
    wcmatch
  ];

  pythonImportsCheck = [ "git_of_theseus" ];

  # No version flag, no python tests
  doCheck = false;

  # https://github.com/erikbern/git-of-theseus/issues/80
  passthru.updateScript = lib.getExe (writeShellApplication {
    name = "git-of-theseus-updater";
    runtimeInputs = [
      common-updater-scripts
      git
      gnugrep
      gnused
    ];
    text = ''
      # clone source repository into temporary location
      repository="$(mktemp -d)"
      trap 'rm -rf $repository' EXIT
      git clone --sparse --single-branch --no-tags --quiet "${finalAttrs.meta.homepage}.git" "$repository"

      # find latest commit which changes the version in setup.py
      if [[ "$(grep -c version= "$repository/setup.py")" != "1" ]]
      then
        echo "Error: failed to determine the line containing the version"
        exit 1
      fi
      version_line_number="$(grep -n --max-count=1 version= "$repository/setup.py" | cut -f1 -d:)"
      version="$(sed -n "''${version_line_number}s/^.*version=\"\([^\"]*\)\".*$/\1/p" "$repository/setup.py")"
      version_rev="$(
        git -C "$repository" blame --first-parent -p "-L$version_line_number,$version_line_number" "$repository/setup.py" \
        | head -n 1 \
        | cut -f1 -d ' '
      )"

      # perform update
      update-source-version "$UPDATE_NIX_ATTR_PATH" "$version" --rev="$version_rev"
    '';
  });

  meta = {
    description = "Analyze how a Git repo grows over time";
    homepage = "https://github.com/erikbern/git-of-theseus";
    license = lib.licenses.asl20;
    maintainers = with lib.maintainers; [ fzakaria ];
    mainProgram = "git-of-theseus-analyze";
  };
})

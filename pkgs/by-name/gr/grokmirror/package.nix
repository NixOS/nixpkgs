{
  lib,
  python3Packages,
  fetchFromGitHub,
  git,
}:

python3Packages.buildPythonPackage (finalAttrs: {
  pname = "grokmirror";
  version = "2.0.12";
  format = "setuptools";

  src = fetchFromGitHub {
    owner = "mricon";
    repo = "grokmirror";
    tag = "v${finalAttrs.version}";
    hash = "sha256-4UwVcE5IYUmAkgbLTFg5Rw5yZUZWkok3iw7LO8pplV4=";
  };

  patchPhase = ''
    runHook prePatch
    substituteInPlace grokmirror/__init__.py \
      --replace-fail "GITBIN = '/usr/bin/git'" "GITBIN = '${lib.getExe git}'"
    runHook postPatch
  '';

  propagatedBuildInputs = with python3Packages; [
    packaging
    requests
  ];

  meta = {
    homepage = "https://github.com/mricon/grokmirror";
    description = "Framework to smartly mirror git repositories";
    license = lib.licenses.gpl3Plus;
    maintainers = with lib.maintainers; [
      dmfrpro
      maxmosk
    ];
  };
})

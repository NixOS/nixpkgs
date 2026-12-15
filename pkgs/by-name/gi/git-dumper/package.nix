{
  lib,
  fetchFromGitHub,
  python3Packages,
}:

python3Packages.buildPythonApplication (finalAttrs: {
  pname = "git-dumper";
  version = "1.0.10";
  pyproject = true;

  src = fetchFromGitHub {
    owner = "arthaud";
    repo = "git-dumper";
    tag = finalAttrs.version;
    hash = "sha256-HcDvTicoworP7EUDmtQsS09Lfj6v1OBbZoDO76mmURM=";
  };

  build-system = [
    python3Packages.setuptools
  ];

  dependencies = with python3Packages; [
    beautifulsoup4
    dulwich
    pysocks
    requests
    requests-pkcs12
  ];

  pythonImportsCheck = [ "git_dumper" ];

  # No python tests nor version flag
  doCheck = false;

  meta = {
    description = "Tool to dump a git repository from a website";
    homepage = "https://github.com/arthaud/git-dumper";
    changelog = "https://github.com/arthaud/git-dumper/releases/tag/${finalAttrs.src.tag}";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [ yechielw ];
    mainProgram = "git-dumper";
  };
})

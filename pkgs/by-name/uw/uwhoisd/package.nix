{
  lib,
  python3,
  fetchFromGitHub,
}:

python3.pkgs.buildPythonApplication (finalAttrs: {
  pname = "uwhoisd";
  version = "0.2.1";
  pyproject = true;

  src = fetchFromGitHub {
    owner = "kgaughan";
    repo = "uwhoisd";
    tag = "v${finalAttrs.version}";
    hash = "sha256-t1Cm1Bt3o29NjVfERv5R7zFTsFuMA8LcsNjkfx73xpM=";
  };

  build-system = with python3.pkgs; [
    hatchling
    hatch-vcs
  ];

  dependencies = with python3.pkgs; [
    beautifulsoup4
    requests
  ];

  # Project has no tests
  doCheck = false;

  meta = {
    description = "Universal WHOIS proxy server";
    homepage = "https://github.com/kgaughan/uwhoisd";
    changelog = "https://github.com/kgaughan/uwhoisd/releases/tag/${finalAttrs.src.tag}";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [ fab ];
  };
})

{
  buildNpmPackage,
  fetchFromGitHub,
  lib,
}:

buildNpmPackage rec {
  pname = "rtlcss";
  version = "4.7.0";

  src = fetchFromGitHub {
    owner = "MohammadYounes";
    repo = "rtlcss";
    rev = "v${version}";
    hash = "sha256-nzvwsl/7FXPJNtvGwVpzD3ghmbkjF1bOsNzqfsDd+Xk=";
  };

  npmDepsHash = "sha256-3E2jskrFBM9+m/wmk4lt0wvuj0f+fncST5vt2BN3Ths=";

  dontNpmBuild = true;

  meta = {
    description = "Framework for converting Left-To-Right (LTR) Cascading Style Sheets(CSS) to Right-To-Left (RTL)";
    mainProgram = "rtlcss";
    homepage = "https://rtlcss.com";
    license = lib.licenses.mit;
    maintainers = [ ];
  };
}

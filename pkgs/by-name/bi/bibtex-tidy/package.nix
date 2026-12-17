{
  lib,
  buildNpmPackage,
  fetchFromGitHub,
  testers,
  bibtex-tidy,
}:

buildNpmPackage rec {
  pname = "bibtex-tidy";
  version = "1.16.1";

  src = fetchFromGitHub {
    owner = "FlamingTempura";
    repo = "bibtex-tidy";
    rev = "v${version}";
    hash = "sha256-TVGeYsuMX4N1x+vPwrhoWJF0e8w9x2s/DwmPOgQZank=";
  };

  npmDepsHash = "sha256-wP/V72ldXiIILy32wXA3+GZBI/Q86Bewtp0PwNRKf8U=";

  passthru.tests = {
    version = testers.testVersion {
      package = bibtex-tidy;
      version = "v${version}";
    };
  };

  meta = {
    changelog = "https://github.com/FlamingTempura/bibtex-tidy/blob/${src.rev}/CHANGELOG.md";
    description = "Cleaner and Formatter for BibTeX files";
    mainProgram = "bibtex-tidy";
    homepage = "https://github.com/FlamingTempura/bibtex-tidy";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [ bertof ];
  };
}

{
  lib,
  buildNpmPackage,
  fetchFromGitHub,
  testers,
  bibtex-tidy,
}:

buildNpmPackage rec {
  pname = "bibtex-tidy";
  version = "1.16.0";

  src = fetchFromGitHub {
    owner = "FlamingTempura";
    repo = "bibtex-tidy";
    rev = "v${version}";
    hash = "sha256-0a3yyC7FQBNQeIyFitb/Afs0MPz7PWofphqDJiST+0k=";
  };

  npmDepsHash = "sha256-NdqMYbmXwyjac5QOSgzbizefvEOb6EFg4kobnRL0Hf0=";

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

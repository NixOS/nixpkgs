{
  melpaBuild,
  fetchFromGitHub,
  git,
  unstableGitUpdater,
  lib,
}:

melpaBuild {
  pname = "elpaca";
  version = "0.2.0-unstable-2026-12-23";

  src = fetchFromGitHub {
    owner = "progfolio";
    repo = "elpaca";
    rev = "f10bd7de66941154c379b06734cc1428a38353f3";
    hash = "sha256-oaYLENqXo6zQGSKTWkfivrbdhk7S4nKuCmRzXN3gZjc=";
  };

  nativeBuildInputs = [ git ];

  passthru.updateScript = unstableGitUpdater { tagPrefix = "v"; };

  meta = {
    homepage = "https://github.com/progfolio/elpaca";
    description = "Elisp package manager";
    license = lib.licenses.gpl3Plus;
    maintainers = with lib.maintainers; [
      abhisheksingh0x558
    ];
  };
}

{
  lib,
  fetchFromGitHub,
  anki-utils,
  nix-update-script,
}:
anki-utils.buildAnkiAddon (finalAttrs: {
  pname = "field-reporter";
  version = "0-unstable-2026-01-12";
  src = fetchFromGitHub {
    owner = "L-M-Sherlock";
    repo = "FieldReporter";
    rev = "429704e05cedc01af322cc04e189428ab08fcb95";
    sha256 = "AaZ9+2B5jQ0QnJIoZfTpY6k+zALP8PKfGpFGsiNlJp0=";
  };

  passthru.updateScript = nix-update-script {
    extraArgs = [ "--version=branch" ];
  };

  meta = {
    description = "Various commonly manually handled Anki language learning/mining related tasks automated (previously auto reorder)";
    longDescription = ''
      The default addon config will not work correctly! See https://github.com/L-M-Sherlock/FieldReporter/blob/master/config.md for config options

      This uses a newer fork, the original repo is incompatible with current anki.
    '';
    homepage = "https://github.com/KamWithK/FieldReporter";
    license = lib.licenses.unfree; # no clear license
    maintainers = with lib.maintainers; [ proitheus ];
  };
})

{
  lib,
  rustPlatform,
  fetchFromGitHub,
  nix-update-script,
}:

rustPlatform.buildRustPackage (finalAttrs: {
  pname = "rubash";
  version = "1.5.3";
  __structuredAttrs = true;

  src = fetchFromGitHub {
    owner = "unixwin";
    repo = "rubash";
    tag = "v${finalAttrs.version}";
    hash = "sha256-hSDB9gx+fjwKHp6ZXw5pr9Kpgxu7L+74OZLtg8IR3zA=";
    fetchSubmodules = true;
  };

  cargoHash = "sha256-Zhzp5nosIEDTTmzdeZX+0YnXBZrhJQksktlhu1mqQr4=";

  doCheck = false; # Tests are running too slow.

  passthru = {
    shellPath = "/bin/rubash";
    updateScript = nix-update-script { };
  };

  meta = {
    description = "Rust GNU Bash compatible shell engine with no POSIX emulation layer";
    homepage = "https://github.com/unixwin/rubash";
    changelog = "https://github.com/unixwin/rubash/blob/${finalAttrs.src.rev}/CHANGELOG.md";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [ eveeifyeve ];
    mainProgram = "rubash";
  };
})

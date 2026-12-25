{
  lib,
  rustPlatform,
  fetchFromGitHub,
  nix-update-script,
}:

rustPlatform.buildRustPackage (finalAttrs: {
  pname = "rubash";
  version = "1.5.7";
  __structuredAttrs = true;

  src = fetchFromGitHub {
    owner = "unixwin";
    repo = "rubash";
    tag = "v${finalAttrs.version}";
    hash = "sha256-kZ9saGQdUq6b811wx+Euc8W7WTFmhGJEoNKpn2yYRcg=";
    fetchSubmodules = true;
  };

  cargoHash = "sha256-YhH8L2eCQLqY3ijQWNGyHBauekI6RsIEMuqEpH+DyUs=";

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

{
  lib,
  fetchFromGitHub,
  rustPlatform,
  coreutils,
  libgit2,
  pkg-config,
  nix-update-script,
}:

rustPlatform.buildRustPackage (finalAttrs: {
  pname = "heatseeker";
  version = "1.11.1";

  src = fetchFromGitHub {
    owner = "rschmitt";
    repo = "heatseeker";
    tag = "v${finalAttrs.version}";
    hash = "sha256-m+g7izEirJXzkcFp8ECQfoU9BDaMZ+94h+v9P7ITf3s=";
  };

  cargoHash = "sha256-vrwCtZmMuKEXXQMDA7uCJrtVv2K4mUZDLdBkAWcTILk=";

  nativeBuildInputs = [ pkg-config ];

  buildInputs = [ libgit2 ];

  # https://github.com/rschmitt/heatseeker/issues/42
  # I've suggested using `/usr/bin/env stty`, but doing that isn't quite as simple
  # as a substitution, and this works since we have the path to coreutils stty.
  patchPhase = ''
    substituteInPlace src/screen/unix.rs --replace "/bin/stty" "${coreutils}/bin/stty"
  '';

  # skip the TTY-only test
  checkFlags = [
    "--skip"
    "screen::unix::tests::winsize_test"
  ];

  passthru.updateScript = nix-update-script { };

  meta = {
    description = "General-purpose fuzzy selector";
    homepage = "https://github.com/rschmitt/heatseeker";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [ novalkun ];
    mainProgram = "hs";
    platforms = lib.platforms.unix;
  };
})

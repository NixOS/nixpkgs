{
  lib,
  stdenv,
  fetchFromGitLab,
  fetchpatch,
  just,
  rustPlatform,
}:
rustPlatform.buildRustPackage (finalAttrs: {
  pname = "clampazzo";
  version = "0.2.0-unstable-2026-12-11";

  src = fetchFromGitLab {
    owner = "nura";
    repo = "clampazzo";
    # TODO: use next tagged release
    #tag = finalAttrs.version;
    rev = "8b55655eb71ecd4ec2a5dfb95111f4a630d81e57";
    hash = "sha256-lXYdXoxLq0aXuSKf3zHuXUm8OEUoAIyKJInm0eoUEus=";
    domain = "gitlab.nura.eco";
  };

  cargoHash = "sha256-kzhB5QXoTdwrIAniJiupRKwCpgtCesqgy3M0+4rQsAg=";

  nativeBuildInputs = [
    just
  ];

  justFlags = [
    "--set"
    "prefix"
    (placeholder "out")
  ];

  #passthru.updateScript = nix-update-script { };

  __structuredAttrs = true;

  meta = {
    homepage = "https://gitlab.nura.eco/nura/clampazzo/";
    description = "User daemon that tries to increase the responsiveness of the compositor, shell, and whichever app currently has focus.";
    license = lib.licenses.gpl3Only;
    maintainers = [ lib.maintainers.ninelore ];
    platforms = lib.platforms.linux;
  };
})

{
  lib,
  stdenv,
  fetchFromGitHub,
  nix-update-script,
  zig_0_17,
}:

let
  zig = zig_0_17;
in
stdenv.mkDerivation (finalAttrs: {
  pname = "fx-sh";
  version = "0.0.18";

  src = fetchFromGitHub {
    owner = "vercel-labs";
    repo = "fx";
    tag = "v${finalAttrs.version}";
    hash = "sha256-4fO/tDl1BwP1ZMFx2s9GK/vBd74dGe8KDdN6B5/+A2E=";
  };

  strictDeps = true;
  __structuredAttrs = true;

  nativeBuildInputs = [ zig ];

  passthru.updateScript = nix-update-script { };

  meta = {
    description = "Unix like coding agent";
    homepage = "https://github.com/vercel-labs/fx";
    license = lib.licenses.asl20;
    maintainers = with lib.maintainers; [
      abhi-kr-2100
      amadejkastelic
    ];
    mainProgram = "fx";
    # TODO: Test support on other unix platforms
    platforms = lib.platforms.linux ++ lib.platforms.darwin;
  };
})

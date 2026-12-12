{
  lib,
  ffmpeg,
  rustPlatform,
  fetchFromGitHub,
  nix-update-script,
}:

rustPlatform.buildRustPackage (finalAttrs: {
  pname = "vidmerger";
  version = "0.4.4";

  src = fetchFromGitHub {
    owner = "TGotwig";
    repo = "vidmerger";
    tag = finalAttrs.version;
    hash = "sha256-85ZjfnoE7tyzWFHOye+xCCVy1TBPr6vl01sXymn3rMw=";
  };

  cargoHash = "sha256-p8cJDjmrR+HhxMZXh0+SG2oTqjqehzKxsqopgV8I7eA=";

  # Running cargo test -- . fails because it expects to have two mp4 files so that it can test the video merging functionalities
  doCheck = false;

  buildInputs = [
    ffmpeg
  ];

  passthru.updateScript = nix-update-script { };

  meta = {
    description = "Merge video & audio files via CLI";
    homepage = "https://github.com/TGotwig/vidmerger";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [ ByteSudoer ];
    mainProgram = "vidmerger";
  };
})

{
  lib,
  ffmpeg,
  rustPlatform,
  fetchFromGitHub,
  nix-update-script,
}:

rustPlatform.buildRustPackage (finalAttrs: {
  pname = "vidmerger";
  version = "0.4.5";

  src = fetchFromGitHub {
    owner = "TGotwig";
    repo = "vidmerger";
    tag = finalAttrs.version;
    hash = "sha256-hzxxXzC5Ju0UZRNvVHvq6QAaogBwZkydXpkPx8UUaOU=";
  };

  cargoLock.lockFile = ./Cargo.lock;

  postPatch = ''
    cp ${finalAttrs.cargoDeps.lockFile} Cargo.lock
  '';

  # Running cargo test -- . fails because it expects to have two mp4 files so that it can test the video merging functionalities
  doCheck = false;

  buildInputs = [
    ffmpeg
  ];

  passthru.updateScript = nix-update-script {
    extraArgs = [ "--generate-lockfile" ];
  };

  meta = {
    description = "Merge video & audio files via CLI";
    homepage = "https://github.com/TGotwig/vidmerger";
    license = with lib.licenses; [
      mit
      commons-clause
    ];
    maintainers = with lib.maintainers; [ ByteSudoer ];
    mainProgram = "vidmerger";
  };
})

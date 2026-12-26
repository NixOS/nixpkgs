{
  lib,
  kubectl,
  rustPlatform,
  fetchFromGitHub,
  installShellFiles,
  makeWrapper,
}:

rustPlatform.buildRustPackage (finalAttrs: {
  pname = "kubie";
  version = "0.28.1";

  src = fetchFromGitHub {
    rev = "v${finalAttrs.version}";
    owner = "kubie-org";
    repo = "kubie";
    sha256 = "sha256-ysbZWPaip8ncNJLC5aLHAjYSMEfZDtg7DSl4CI7NKEI=";
  };

  buildNoDefaultFeatures = true;

  cargoHash = "sha256-Qh1iXyFPxCQzE6ECacceMnAVSjUDaCp7q71prXAHGoE=";

  nativeBuildInputs = [
    installShellFiles
    makeWrapper
  ];

  postInstall = ''
    installShellCompletion completion/kubie.{bash,fish}

    wrapProgram "$out/bin/kubie" \
      --prefix PATH : "${
        lib.makeBinPath [
          kubectl
        ]
      }"
  '';

  meta = {
    description = "Shell independent context and namespace switcher for kubectl";
    mainProgram = "kubie";
    homepage = "https://github.com/kubie-org/kubie";
    license = lib.licenses.zlib;
    maintainers = with lib.maintainers; [ illiusdope ];
  };
})

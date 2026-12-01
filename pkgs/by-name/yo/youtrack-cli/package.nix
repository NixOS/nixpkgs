{
  lib,
  buildGoModule,
  fetchFromGitHub,
  makeBinaryWrapper,
  versionCheckHook,
}:

buildGoModule (finalAttrs: {
  pname = "youtrack-cli";
  version = "1.0.0";

  __structuredAttrs = true;

  src = fetchFromGitHub {
    owner = "JetBrains";
    repo = "youtrack-cli";
    tag = "v${finalAttrs.version}";
    hash = "sha256-b4dcorFZLR2WwpgINlEs0PCZIGcdv8UvsJcRZux815c=";
  };

  vendorHash = "sha256-Kjoq3AdBQE2rPvpljlcQPE1z5N8OqYqZkrajsWGPHKg=";

  subPackages = [ "." ];

  nativeBuildInputs = [ makeBinaryWrapper ];

  env.CGO_ENABLED = 0;

  ldflags = [
    "-s"
    "-w"
    "-X github.com/JetBrains/youtrack-cli/internal.Version=${finalAttrs.version}"
  ];

  postInstall = ''
    mv "$out/bin/youtrack-cli" "$out/bin/youtrack"
    wrapProgram "$out/bin/youtrack" --set-default YOUTRACK_NO_UPDATE 1
  '';

  nativeInstallCheckInputs = [ versionCheckHook ];
  doInstallCheck = true;

  meta = {
    description = "Official cli for youtrack (jetbrains)";
    homepage = "https://github.com/JetBrains/youtrack-cli";
    changelog = "https://github.com/JetBrains/youtrack-cli/releases/tag/${finalAttrs.src.tag}";
    license = lib.licenses.asl20;
    maintainers = [ lib.maintainers.brokenpip3 ];
    mainProgram = "youtrack";
  };
})

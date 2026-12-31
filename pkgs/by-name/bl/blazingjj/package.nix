{
  lib,
  rustPlatform,
  fetchFromGitHub,
  makeBinaryWrapper,
  jujutsu,
  gitMinimal,
  versionCheckHook,
}:
rustPlatform.buildRustPackage (finalAttrs: {
  pname = "blazingjj";
  version = "0.9.0";

  src = fetchFromGitHub {
    owner = "blazingjj";
    repo = "blazingjj";
    tag = "v${finalAttrs.version}";
    hash = "sha256-dF+X83waJz8KqhPMwoocVqhBshd/tEgBvXmgxqySAVc=";
  };

  cargoHash = "sha256-h0uiZZg0kj2HUqVa6wHeVhn6ZLxntroN3LDT1n31b38=";

  nativeBuildInputs = [ makeBinaryWrapper ];

  nativeCheckInputs = [
    jujutsu
    gitMinimal
  ];

  postInstall = ''
    wrapProgram $out/bin/blazingjj \
      --prefix PATH : ${lib.makeBinPath [ jujutsu ]}
  '';

  nativeInstallCheckInputs = [
    versionCheckHook
  ];
  doInstallCheck = true;

  checkFlags = [
    # This tests checks the output of `jj diff`. However, `jj diff` had a change upstream making the test fail. Skip for now, until the test is updated.
    "--skip=commander::files::tests::get_file_diff"
  ];

  __structuredAttrs = true;

  meta = {
    description = "TUI for Jujutsu/jj";
    homepage = "https://github.com/blazingjj/blazingjj";
    changelog = "https://github.com/blazingjj/blazingjj/releases/tag/v${finalAttrs.version}";
    mainProgram = "blazingjj";
    license = lib.licenses.asl20;
    maintainers = with lib.maintainers; [
      peret
    ];
  };
})

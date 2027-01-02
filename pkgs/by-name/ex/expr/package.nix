{
  lib,
  buildGoModule,
  fetchFromGitHub,
}:

buildGoModule (finalAttrs: {
  pname = "expr";
  version = "1.18.2";

  src = fetchFromGitHub {
    owner = "expr-lang";
    repo = "expr";
    tag = "v${finalAttrs.version}";
    hash = "sha256-K1Ft6Q6yt9Pj4xNdxWRf6MFZ0DNLQsh2eqFSZfQH8yk=";
  };

  sourceRoot = "${finalAttrs.src.name}/repl";

  vendorHash = "sha256-VqpiutVR1fEum5CkuUCyUWaT+Xy/XuU9/bIy94tLvV0=";

  ldflags = [
    "-s"
    "-w"
  ];

  postInstall = ''
    mv $out/bin/{repl,expr}
  '';

  meta = {
    description = "Expression language and expression evaluation for Go";
    homepage = "https://github.com/expr-lang/expr";
    changelog = "https://github.com/expr-lang/expr/releases/tag/${finalAttrs.src.tag}";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [ hythera ];
    mainProgram = "expr";
  };
})

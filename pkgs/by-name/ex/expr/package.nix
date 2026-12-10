{
  lib,
  buildGoModule,
  fetchFromGitHub,
}:

buildGoModule (finalAttrs: {
  pname = "expr";
  version = "1.18.1";

  src = fetchFromGitHub {
    owner = "expr-lang";
    repo = "expr";
    tag = "v${finalAttrs.version}";
    hash = "sha256-nwMtxTQoOAAAZMybppnqULyiCXf+YZ932K0qVlfFfbo=";
  };

  sourceRoot = "${finalAttrs.src.name}/repl";

  vendorHash = "sha256-MeWCuQiVcT1Rb6jH3JOo6muMbctqligKFbrvc1p4pXk=";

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

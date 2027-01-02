{
  buildGoModule,
  fetchFromGitHub,
  lib,
  nix-update-script,
}:

buildGoModule (finalAttrs: {
  pname = "godevccu";
  version = "0.17.0";
  __structuredAttrs = true;

  src = fetchFromGitHub {
    owner = "SukramJ";
    repo = "godevccu";
    tag = "v${finalAttrs.version}";
    hash = "sha256-1DVvGyKvpdVI2zI4vuwCZFWJ6sL2qwITiR/8rGhqrC0=";
  };

  vendorHash = "sha256-SNl9gB/x++LS4qChvmwz7+35x4n7IWXezMt3veNH1K8=";

  passthru.updateScript = nix-update-script { };

  meta = {
    changelog = "https://github.com/SukramJ/godevccu/blob/${finalAttrs.src.tag}/CHANGELOG.md";
    description = "Virtual HomeMatic CCU with XML-RPC & JSON-RPC servers";
    homepage = "https://github.com/SukramJ/godevccu";
    license = lib.licenses.mit;
    maintainers = [ lib.maintainers.dotlambda ];
    mainProgram = "godevccu";
  };
})

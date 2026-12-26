{
  buildGoModule,
  fetchFromGitHub,
  lib,
  nix-update-script,
}:

buildGoModule (finalAttrs: {
  pname = "godevccu";
  version = "0.15.0";
  __structuredAttrs = true;

  src = fetchFromGitHub {
    owner = "SukramJ";
    repo = "godevccu";
    tag = "v${finalAttrs.version}";
    hash = "sha256-TlQ35eH+7lYmurHv/p1XlRMNkpOaDaIXX6/4M2lMVO8=";
  };

  vendorHash = "sha256-xX+cl3EwBvAsJuZLR1Pv+gH2AsoICkKvKM9tco/QamA=";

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

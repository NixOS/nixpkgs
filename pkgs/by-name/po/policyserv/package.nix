{
  lib,
  buildGoModule,
  fetchFromGitHub,
  nix-update-script,
  nixosTests,
}:

buildGoModule (finalAttrs: {
  pname = "policyserv";
  version = "1.8.1";

  src = fetchFromGitHub {
    owner = "matrix-org";
    repo = "policyserv";
    tag = "v${finalAttrs.version}";
    hash = "sha256-eQ+L6g4uWJa8RSETtfjq8UCGbLWCYZg4cxjKx9qO7Vo=";
  };

  vendorHash = "sha256-5mkqNUkAgBvikqCwodr8b91IPZmTg4jcgfCBToJ4i8A=";

  subPackages = [ "cmd/..." ];

  ldflags = [ "-s" ];

  postInstall = ''
    install -d $out/share/policyserv
    cp -a migrations $out/share/policyserv/
  '';

  postFixup = ''
    # give the "app" a readable name, e.g. for ps, top
    mv $out/bin/{app,policyserv}
  '';

  passthru = {
    updateScript = nix-update-script { };
    tests = { inherit (nixosTests) policyserv; };
  };

  __structuredAttrs = true;

  meta = {
    description = "MSC4284 Policy Server implementation";
    homepage = "https://github.com/matrix-org/policyserv";
    changelog = "https://github.com/matrix-org/policyserv/releases/tag/${finalAttrs.src.tag}";
    license = lib.licenses.asl20;
    maintainers = with lib.maintainers; [ hexa ];
    mainProgram = "policyserv";
  };
})

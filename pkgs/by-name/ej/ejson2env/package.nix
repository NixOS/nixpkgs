{
  lib,
  buildGoModule,
  fetchFromGitHub,
  nix-update-script,
  testers,
  callPackage,
  ejson2env,
}:

buildGoModule (finalAttrs: {
  pname = "ejson2env";
  version = "2.1.1";

  src = fetchFromGitHub {
    owner = "Shopify";
    repo = "ejson2env";
    rev = "v${finalAttrs.version}";
    sha256 = "sha256-5lYFXS67IgSZXykEGrf0l0Rb3UxQEjPaCxn35gBmx4Y=";
  };

  vendorHash = "sha256-7btFTubusvtR//L+JqSqswkEJ6LQm6QMWhyFXb3GurI=";

  ldflags = [
    "-s"
    "-w"
    "-X main.version=${finalAttrs.version}"
  ];

  passthru = {
    updateScript = nix-update-script { };
    tests = {
      version = testers.testVersion { package = ejson2env; };
      decryption = callPackage ./test-decryption.nix { };
    };
  };

  meta = {
    description = "Decrypt EJSON secrets and export them as environment variables";
    homepage = "https://github.com/Shopify/ejson2env";
    maintainers = with lib.maintainers; [ viraptor ];
    license = lib.licenses.mit;
    mainProgram = "ejson2env";
  };
})

{
  lib,
  fetchFromGitHub,
  rustPlatform,
  aws-lc,
  pkg-config,
  stu,
  testers,
}:

rustPlatform.buildRustPackage (finalAttrs: {
  pname = "stu";
  version = "0.8.0";

  src = fetchFromGitHub {
    owner = "lusingander";
    repo = "stu";
    rev = "v${finalAttrs.version}";
    hash = "sha256-bWhHNWOTgnIDcsB/ug4J9zbLTB5lpqJ3VZV2EbBG1lk=";
  };

  cargoHash = "sha256-hyKHbJXWf2WVCGr5F9pU/jMeA7IemqOzUkTyDRT9MV0=";

  nativeBuildInputs = [ pkg-config ];

  buildInputs = [ aws-lc ];

  # The terminal E2E tests require Docker to run LocalStack,
  # which is not available in the Nix build sandbox.
  cargoTestFlags = [ "--bins" ];

  passthru.tests.version = testers.testVersion { package = stu; };

  meta = {
    description = "Terminal file explorer for S3 buckets";
    changelog = "https://github.com/lusingander/stu/releases/tag/v${finalAttrs.version}";
    homepage = "https://lusingander.github.io/stu/";
    license = lib.licenses.mit;
    maintainers = [ lib.maintainers.Nebucatnetzer ];
    mainProgram = "stu";
  };
})

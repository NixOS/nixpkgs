{
  lib,
  buildGoModule,
  fetchFromGitHub,
  git,
  makeWrapper,
  python3,
  runCommand,
  versionCheckHook,
  nix-update-script,
}:

buildGoModule (finalAttrs: {
  pname = "apgr";
  version = "0.13.1";

  __structuredAttrs = true;

  src = fetchFromGitHub {
    owner = "Knowledge-Forge-AI";
    repo = "agentic-praxis-grimoire";
    tag = "v${finalAttrs.version}";
    hash = "sha256-i11ES/D7TzEJBXUQCIPAKij5QDmaLOHohaIr3GAZTLc=";
  };

  # The module has no dependencies.
  vendorHash = null;

  subPackages = [ "cmd/apgr" ];

  # Separate nested modules used as fixtures; upstream's `go test ./...`
  # does not descend into them either.
  excludedPackages = [ "testing/fixtures/context-eval" ];

  env.CGO_ENABLED = 0;

  ldflags = [
    "-s"
    "-X github.com/Knowledge-Forge-AI/agentic-praxis-grimoire/internal/buildinfo.Version=${finalAttrs.version}"
  ];

  # Upstream stamps the SHA-256 of the skill metadata corpus the binary embeds.
  preBuild = ''
    corpus=$(sha256sum src/agentic_praxis_grimoire/resources/skill-metadata.json | cut -d' ' -f1)
    ldflags+=("-X github.com/Knowledge-Forge-AI/agentic-praxis-grimoire/internal/buildinfo.CorpusFingerprint=$corpus")
  '';

  nativeBuildInputs = [ makeWrapper ];

  # Parity tests compare against upstream's Python reference scripts.
  nativeCheckInputs = [
    git
    python3
  ];

  # Run the whole module's tests, not only the built subpackage. Upstream's
  # tests expect an unstamped build, so drop the release ldflags for them.
  # Some tests build scratch consumer modules with `go` through local
  # replace directives; they must not inherit -mod=vendor.
  preCheck = ''
    unset subPackages
    ldflags=()
    export GOFLAGS="''${GOFLAGS//-mod=vendor/}"
    export HOME="$TMPDIR"
  '';

  # Repository history analysis runs git. Suffixing keeps a git the user
  # already has on PATH in front of this one.
  postInstall = ''
    wrapProgram $out/bin/apgr --suffix PATH : ${lib.makeBinPath [ git ]}
  '';

  doInstallCheck = true;
  nativeInstallCheckInputs = [ versionCheckHook ];

  passthru = {
    updateScript = nix-update-script { };
    tests.smoke = runCommand "${finalAttrs.pname}-smoke-test" { nativeBuildInputs = [ git ]; } ''
      export HOME="$TMPDIR"
      ${lib.getExe python3} ${./smoke-test.py} ${finalAttrs.finalPackage} ${finalAttrs.version}
      touch "$out"
    '';
  };

  meta = {
    description = "Agentic Praxis Grimoire CLI for skill discovery, repository checks and reports";
    homepage = "https://github.com/Knowledge-Forge-AI/agentic-praxis-grimoire";
    changelog = "https://github.com/Knowledge-Forge-AI/agentic-praxis-grimoire/releases/tag/v${finalAttrs.version}";
    license = lib.licenses.agpl3Plus;
    maintainers = with lib.maintainers; [ lair001 ];
    mainProgram = "apgr";
  };
})

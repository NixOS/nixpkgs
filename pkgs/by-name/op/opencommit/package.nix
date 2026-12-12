{
  lib,
  buildNpmPackage,
  fetchFromGitHub,
  gitMinimal,
  nix-update-script,
  npm-lockfile-fix,
}:

buildNpmPackage (finalAttrs: {
  __structuredAttrs = true;

  pname = "opencommit";
  version = "4.0.1";

  src = fetchFromGitHub {
    owner = "di-sukharev";
    repo = "opencommit";
    tag = "v${finalAttrs.version}";
    hash = "sha256-kdzXBTTWVa/lc9kyqzuu74eKbBrUYS9ywzjSmnTg3xY=";
    postFetch = ''
      # Fix lockfile issues with bundled dependencies
      ${lib.getExe npm-lockfile-fix} $out/package-lock.json
    '';
  };

  npmDepsHash = "sha256-utR+6h+H49oJeGPi/RncqCBor6pcmGVdnf/uhIvoFo4=";

  doCheck = true;

  # The tests start HTTP servers on 127.0.0.1.
  __darwinAllowLocalNetworking = true;

  nativeCheckInputs = [ gitMinimal ];

  checkPhase = ''
    runHook preCheck
    npm run test:unit
    runHook postCheck
  '';

  passthru.updateScript = nix-update-script { };

  meta = {
    description = "Generate git commit messages with an LLM";
    homepage = "https://github.com/di-sukharev/opencommit";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [ iamanaws ];
    mainProgram = "oco";
  };
})

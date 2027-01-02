{
  lib,
  buildGoModule,
  fetchFromGitHub,
  git,
  nix-update-script,
  runCommand,
}:

buildGoModule (finalAttrs: {
  pname = "remedy";
  version = "1.1";

  __structuredAttrs = true;

  src = fetchFromGitHub {
    owner = "elzorrorebelde";
    repo = "remedy";
    # upstream tags have no "v" prefix
    tag = finalAttrs.version;
    hash = "sha256-lhT7LgcImCqMsI44zU5qbCogtW73k4HmIH1cQIHCuAA=";
  };

  vendorHash = "sha256-5Xakc3ou2xJWQKzpgHkv5xTihRtU+9pFD+Afbjoeiks=";

  subPackages = [ "cmd/remedy" ];

  # remedy downloads its JSON schema over HTTPS on every run
  # (internal/pkg/core/environment.go). Point it at the schema shipped with this
  # version instead, so that it validates offline and reproducibly.
  postPatch = ''
    substituteInPlace internal/pkg/core/environment.go \
      --replace-fail \
        "https://raw.githubusercontent.com/elzorrorebelde/remedy/master/docs/schema.json" \
        "file://${placeholder "out"}/share/remedy/schema.json"
  '';

  postInstall = ''
    install -Dm644 docs/schema.json $out/share/remedy/schema.json
  '';

  # only ./cmd/remedy is built, but the whole test suite should run
  preCheck = ''
    unset subPackages
  '';

  passthru.tests.smoke =
    runCommand "${finalAttrs.pname}-smoke-test"
      {
        nativeBuildInputs = [
          finalAttrs.finalPackage
          git
        ];
      }
      ''
        export HOME=$(mktemp -d)
        git init -q work && cd work
        git config user.email "test@example.com"
        git config user.name "Test"
        printf 'package main\n' > main.go
        git add -A && git commit -qm init
        printf 'Copyright {{range .Owners}}{{.YearRange}} {{.Owner}}{{end}}\n' > license-header.txt
        # `since` must be a full revision, which only exists after the first commit
        cat > remedy.json <<EOF
        {
          "headerFile": "./license-header.txt",
          "style": "SlashSlash",
          "includes": ["**/*.go"],
          "owners": [{ "identifier": "Test", "emails": ["test@example.com"], "since": "$(git rev-parse HEAD)" }]
        }
        EOF
        remedy
        grep -q 'Copyright' main.go
        touch $out
      '';

  passthru.updateScript = nix-update-script { };

  meta = {
    description = "Utility to manage license headers in source files";
    homepage = "https://github.com/elzorrorebelde/remedy";
    changelog = "https://github.com/elzorrorebelde/remedy/releases/tag/${finalAttrs.version}";
    license = lib.licenses.asl20;
    mainProgram = "remedy";
    maintainers = with lib.maintainers; [ elzorrorebelde ];
  };
})

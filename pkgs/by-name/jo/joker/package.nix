{
  lib,
  buildGoModule,
  fetchFromGitHub,
  nix-update-script,
}:

buildGoModule (finalAttrs: {
  pname = "joker";
  version = "1.10.0";

  src = fetchFromGitHub {
    rev = "v${finalAttrs.version}";
    owner = "candid82";
    repo = "joker";
    sha256 = "sha256-IiGDfOeKCzBT4z6iYo2Uj8pqJAVD1Fyr0PIv/cETrXQ=";
  };

  vendorHash = "sha256-KR6ESA9xH8bxjSR9rvJuIy4JYmQ3wctYYuK3xu/gTCI=";

  doCheck = false;

  # goModules inherits preBuild and GOFLAGS=-mod=vendor, so `go generate` would run in vendor
  # mode before vendor/ exists and fail with "inconsistent vendoring"
  overrideModAttrs = _: { preBuild = ""; };

  preBuild = ''
    go generate ./...
  '';

  subPackages = [ "." ];

  passthru.updateScript = nix-update-script { };

  meta = {
    homepage = "https://github.com/candid82/joker";
    description = "Small Clojure interpreter and linter written in Go";
    mainProgram = "joker";
    license = lib.licenses.epl10;
    maintainers = with lib.maintainers; [ andrestylianos ];
  };
})

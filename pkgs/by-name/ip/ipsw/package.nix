{
  lib,
  stdenv,
  fetchFromGitHub,
  buildGoModule,
}:

buildGoModule (finalAttrs: {
  version = "3.1.761";
  pname = "ipsw";

  src = fetchFromGitHub {
    owner = "blacktop";
    repo = "ipsw";
    tag = "v${finalAttrs.version}";
    hash = "sha256-J1GRfsShxqnA/bEyEWn25X2jfDaZNgLvjTfaY7BA3lY=";
  };

  # Files behind the `sandbox` build tag import the closed-source pkg/sandbox,
  # which is not in the repository. `go mod vendor` resolves the imports of
  # every build tag and fails; `go mod download` does not.
  proxyVendor = true;
  vendorHash = "sha256-/MxmIsPjjVKDfmkTRm9n8dKelRfdmEYmfTUOnOMRt+Y=";

  ldflags = [
    "-s"
    "-w"
    "-X github.com/blacktop/ipsw/cmd/ipsw/cmd.AppVersion=${finalAttrs.version}"
    "-X github.com/blacktop/ipsw/cmd/ipsw/cmd.AppBuildCommit=${finalAttrs.src.tag}"
  ];

  subPackages = [
    "cmd/ipsw"
  ];

  meta = {
    description = "iOS/macOS Research Swiss Army Knife";
    homepage = "https://blacktop.github.io/ipsw";
    license = lib.licenses.mit;
    maintainers = [ lib.maintainers.viraptor ];
    platforms = lib.platforms.unix;
    mainProgram = "ipsw";
  };
})

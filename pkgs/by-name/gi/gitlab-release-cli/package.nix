{
  lib,
  fetchFromGitLab,
  buildGoModule,
  stdenv,
}:

buildGoModule (finalAttrs: {
  pname = "gitlab-release-cli";
  version = "0.24.0";

  src = fetchFromGitLab {
    owner = "gitlab-org";
    repo = "release-cli";
    rev = "v${finalAttrs.version}";
    hash = "sha256-ivOyDctjDfA4iGhZ0UxHTQYQGSQuQYDxndSn+IpOaJQ=";
  };

  vendorHash = "sha256-UwDMRsWbk8rEv2d5FssIzCLby68YZULoxd3/JGLsCQU=";

  checkFlags = lib.optionals stdenv.hostPlatform.isDarwin [
    # Skip failing test
    "-skip=TestHTTPSCustomCA"
  ];

  __structuredAttrs = true;

  meta = {
    description = "Toolset to create, retrieve and update releases on GitLab";
    homepage = "https://gitlab.com/gitlab-org/release-cli";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [ kilimnik ];
    mainProgram = "release-cli";
    problems.removal = {
      message = "`gitlab-release-cli` is deprecated upstream and will be removed from Nixpkgs 27.05. Please switch to `glab`.";
      urls = [ "https://gitlab.com/gitlab-org/cli" ];
    };
  };
})

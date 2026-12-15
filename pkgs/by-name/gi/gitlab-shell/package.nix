{
  lib,
  fetchFromGitLab,
  buildGoModule,
  libkrb5,
}:

buildGoModule (finalAttrs: {
  pname = "gitlab-shell";
  version = "14.61.0";

  # nixpkgs-update: no auto update
  src = fetchFromGitLab {
    owner = "gitlab-org";
    repo = "gitlab-shell";
    rev = "v${finalAttrs.version}";
    hash = "sha256-xnejThcqY+u/N0DKcE5CPH7CqZUupwKuJP+AG3SIVdo=";
  };

  buildInputs = [
    libkrb5
  ];

  patches = [
    ./remove-hardcoded-locations.patch
  ];

  vendorHash = "sha256-JYqfJJUMYFzJwtGPuhFIPv5F2/J8YPsuxQQ6w8uoqII=";

  subPackages = [
    "cmd/gitlab-shell"
    "cmd/gitlab-sshd"
    "cmd/gitlab-shell-check"
    "cmd/gitlab-shell-authorized-principals-check"
    "cmd/gitlab-shell-authorized-keys-check"
    "support/make_necessary_dirs"
  ];

  postInstall = ''
    mkdir -p $out/support
    mv $out/bin/make_necessary_dirs $out/support/
    cp "$NIX_BUILD_TOP/source"/VERSION $out/
  '';
  doCheck = false;

  meta = {
    description = "SSH access and repository management app for GitLab";
    homepage = "http://www.gitlab.com/";
    platforms = lib.platforms.linux;
    teams = [ lib.teams.gitlab ];
    license = lib.licenses.mit;
  };
})

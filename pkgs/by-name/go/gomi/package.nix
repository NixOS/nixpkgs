{
  lib,
  buildGoModule,
  fetchFromGitHub,
}:

buildGoModule (finalAttrs: {
  pname = "gomi";
  version = "1.14.2";

  src = fetchFromGitHub {
    owner = "babarot";
    repo = "gomi";
    tag = "v${finalAttrs.version}";
    hash = "sha256-xKZoS+AP7R5YuTrbLjmmDcxeof5QNQEraN+Mt4rzpQU=";
    # populate values that require us to use git. By doing this in postFetch we
    # can delete .git afterwards and maintain better reproducibility of the src.
    leaveDotGit = true;
    postFetch = ''
      cd $out
      git show --format='%h' HEAD --quiet > ldflags_revision
      date --utc --date="@$(git show --format='%ct' HEAD --quiet)" +'%Y-%m-%dT%H:%M:%SZ' > ldflags_buildDate
      find . -type d -name .git -print0 | xargs -0 rm -rf
    '';
  };

  vendorHash = "sha256-NkrLUwxk57WsF9vWZqMFDX6DeBOA7gkNEIdFMsW1Iy0=";

  subPackages = [ "." ];

  # Add version information fetched from the repository to ldflags.
  # https://github.com/babarot/gomi/blob/v1.14.2/.goreleaser.yaml#L20-L22
  ldflags = [
    "-X main.version=v${finalAttrs.version}"
  ];
  preBuild = ''
    ldflags+=("-X main.revision=$(cat ldflags_revision)")
    ldflags+=("-X main.buildDate=$(cat ldflags_buildDate)")
  '';

  __structuredAttrs = true;

  meta = {
    description = "Replacement for UNIX rm command";
    homepage = "https://github.com/babarot/gomi";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [
      mimame
      ozkutuk
    ];
    mainProgram = "gomi";
  };
})

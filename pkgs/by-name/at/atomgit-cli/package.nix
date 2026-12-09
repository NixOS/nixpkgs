{
  _experimental-update-script-combinators,
  lib,
  stdenv,
  buildGoModule,
  fetchgit,
  gitMinimal,
  gitUpdater,
  nix-update-script,
  makeWrapper,
  versionCheckHook,
  writableTmpDirAsHomeHook,
  xdg-utils,
}:

buildGoModule (finalAttrs: {
  __structuredAttrs = true;

  pname = "atomgit-cli";
  version = "0.7.4";

  src = fetchgit {
    url = "https://atomgit.com/hust-open-atom-club/atomgit-cli.git";
    rev = "v${finalAttrs.version}";
    hash = "sha256-8Q/LvACc3qsPwhCCYrq0LU+ji39KhjZ90qkhGM/v6AQ=";
  };

  vendorHash = "sha256-2YBsLa+pX6+ZAf+kLh2I0FJdbggdC8TBUAOOcoJuhaQ=";

  subPackages = [ "cmd/ag-cli" ];

  __darwinAllowLocalNetworking = finalAttrs.finalPackage.doCheck;
  preCheck = ''
    # Test all packages, not only cmd/ag-cli.
    unset subPackages
  '';

  ldflags = [
    "-s"
    "-w"
    "-X atomgit.com/hust-open-atom-club/atomgit-cli/internal/version.Version=v${finalAttrs.version}"
    "-X atomgit.com/hust-open-atom-club/atomgit-cli/internal/version.Commit=${finalAttrs.src.rev}"
    "-X atomgit.com/hust-open-atom-club/atomgit-cli/internal/version.BuildDate=2026-07-18T16:40:02Z"
  ];

  nativeBuildInputs = [ makeWrapper ];

  passthru.updateScript = _experimental-update-script-combinators.sequence [
    (gitUpdater { rev-prefix = "v"; }).command
    (nix-update-script { extraArgs = [ "--version=skip" ]; })
  ];

  postFixup = ''
    wrapProgram $out/bin/ag-cli \
      --prefix PATH : ${
        lib.makeBinPath ([ gitMinimal ] ++ lib.optionals stdenv.hostPlatform.isLinux [ xdg-utils ])
      }
  '';

  nativeInstallCheckInputs = [
    gitMinimal
    versionCheckHook
    writableTmpDirAsHomeHook
  ];
  versionCheckProgramArg = "version";
  versionCheckKeepEnvironment = [ "HOME" ];
  doInstallCheck = true;

  meta = {
    description = "Command-line interface for AtomGit";
    homepage = "https://atomgit.com/hust-open-atom-club/atomgit-cli";
    changelog = "https://atomgit.com/hust-open-atom-club/atomgit-cli/tags/v${finalAttrs.version}";
    license = lib.licenses.mulan-psl2;
    mainProgram = "ag-cli";
    maintainers = [ lib.maintainers.silicalet ];
  };
})

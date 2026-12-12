{
  lib,
  buildGoModule,
  buildNpmPackage,
  fetchFromGitHub,
  nodejs_22,
  versionCheckHook,
  nix-update-script,
}:

buildGoModule (finalAttrs: {
  pname = "zasper";
  version = "2.3.1";

  __structuredAttrs = true;

  src = fetchFromGitHub {
    owner = "zasper-io";
    repo = "zasper";
    tag = "v${finalAttrs.version}";
    hash = "sha256-r3c5wUGOWMqyGcWu6OLphx3f0RT9/xbd7o+AHQlAhHI=";
  };

  vendorHash = "sha256-RLrxeBYqLPbfTVb4pAsnX3Pk62e6D7JyTAPHedpYJhc=";

  # The Go binary embeds ui/build (see spa.go), so the web UI is built first.
  ui = buildNpmPackage {
    pname = "${finalAttrs.pname}-ui";
    inherit (finalAttrs) version src;
    sourceRoot = "${finalAttrs.src.name}/ui";

    __structuredAttrs = true;
    nodejs = nodejs_22;
    npmDepsHash = "sha256-oUod24CF7K9A8CYSF6VaCiRGZqWxVNG6fDjV6UNzEeY=";

    installPhase = ''
      runHook preInstall
      cp -r build $out
      runHook postInstall
    '';
  };

  preBuild = ''
    cp -r ${finalAttrs.ui} ui/build
    chmod -R u+w ui/build
  '';

  # The desktop (Wails) build is macOS-only; the default build is the web app.
  subPackages = [ "." ];

  ldflags = [
    "-s"
    "-X main.version=${finalAttrs.version}"
    "-X main.installMethod=nix"
  ];

  doInstallCheck = true;
  nativeInstallCheckInputs = [ versionCheckHook ];
  versionCheckProgramArg = "--version";

  passthru = {
    inherit (finalAttrs) ui;
    updateScript = nix-update-script { extraArgs = [ "--subpackage=ui" ]; };
  };

  meta = {
    description = "High-performance IDE for Jupyter notebooks";
    homepage = "https://zasper.io";
    changelog = "https://github.com/zasper-io/zasper/blob/v${finalAttrs.version}/CHANGELOG.md";
    license = lib.licenses.agpl3Only;
    maintainers = with lib.maintainers; [ nothr ];
    mainProgram = "zasper";
    platforms = lib.platforms.unix;
  };
})

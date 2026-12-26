{
  lib,
  stdenvNoCC,
  fetchurl,
  makeWrapper,
  nix-update-script,
}:

stdenvNoCC.mkDerivation (finalAttrs: {
  pname = "lume";
  version = "0.11.0";

  src = fetchurl {
    url = "https://github.com/trycua/cua/releases/download/lume-v${finalAttrs.version}/lume-${finalAttrs.version}-darwin-arm64.tar.gz";
    hash = "sha256-v8l89KWFtpJnR/1P1uT8enhDeFWm/XGAvxBR7I2kXZE=";
  };

  sourceRoot = ".";

  strictDeps = true;
  __structuredAttrs = true;

  nativeBuildInputs = [ makeWrapper ];

  # The `com.apple.vm.networking` entitlement is only valid with upstream's
  # signature and provisioning profile, so the bundle must stay untouched
  dontFixup = true;

  installPhase = ''
    runHook preInstall

    # Lume is a CLI that's only bundled for its provisioning profile, so install
    # it to `share/lume` like upstream's `.pkg` (`/usr/local/share/lume/lume.app`)
    # instead of `Applications`, which would put it in Spotlight
    mkdir -p $out/share/lume
    cp -R lume.app $out/share/lume/

    # Stop `lume update --apply` from reinstalling Lume outside of Nix
    makeWrapper $out/share/lume/lume.app/Contents/MacOS/lume $out/bin/lume \
      --set-default LUME_UPDATE_CHECK 0

    runHook postInstall
  '';

  passthru.updateScript = nix-update-script {
    extraArgs = [ "--version-regex=lume-v(.*)" ];
  };

  meta = {
    description = "Create and run macOS and Linux VMs on Apple silicon from the CLI, a local HTTP API or MCP";
    homepage = "https://cua.ai/docs/lume";
    changelog = "https://github.com/trycua/cua/blob/lume-v${finalAttrs.version}/libs/lume/CHANGELOG.md";
    license = lib.licenses.mit;
    mainProgram = "lume";
    maintainers = with lib.maintainers; [ Enzime ];
    platforms = [ "aarch64-darwin" ];
    sourceProvenance = with lib.sourceTypes; [ binaryNativeCode ];
  };
})

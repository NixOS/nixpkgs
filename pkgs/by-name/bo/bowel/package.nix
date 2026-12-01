{
  lib,
  buildGoModule,
  fetchFromGitHub,
  makeWrapper,
  mihomo,
  gtk4,
  glib,
  vulkan-loader,
  nix-update-script,
}:

buildGoModule (finalAttrs: {
  pname = "bowel";
  version = "0.6.0";
  __structuredAttrs = true;

  src = fetchFromGitHub {
    owner = "21stware";
    repo = "bowel";
    tag = "v${finalAttrs.version}";
    hash = "sha256-UXN7/tHXIHAtDVfbHcgFHJb3M9DV3Lr8wfSMvPJo62s=";
  };

  vendorHash = "sha256-31xWROcVPwZZ1hAy7AmL3npNhETqaB69aXtem+7rPaA=";

  nativeBuildInputs = [ makeWrapper ];

  buildPhase = ''
    runHook preBuild
    go tool mygo build -platform linux/$GOARCH .
    runHook postBuild
  '';

  # Kept out of bin/, MyGo uses its executable name as window class
  # and app id, which makeWrapper would change to .bowel-wrapped
  installPhase = ''
    runHook preInstall

    stage=build/linux-$GOARCH
    install -Dm755 "$stage/bowel" $out/libexec/bowel
    cp -r "$stage/fonts" $out/libexec/fonts

    install -Dm644 "$stage/bowel-256x256.png" $out/share/icons/hicolor/256x256/apps/bowel.png
    install -Dm644 "$stage/bowel-512x512.png" $out/share/icons/hicolor/512x512/apps/bowel.png
    install -Dm644 "$stage/bowel.desktop" $out/share/applications/bowel.desktop

    install -Dm644 LICENSE PACKAGING-EXCEPTION.md -t $out/share/licenses/bowel
    install -Dm644 "$stage/fonts/"*License.txt -t $out/share/licenses/bowel
    install -Dm644 assets/flags/LICENSE.md $out/share/licenses/bowel/flags-LICENSE.md

    runHook postInstall
  '';

  # MOHO_CORE: use system mihomo instead of the bundled core
  postFixup = ''
    makeWrapper $out/libexec/bowel $out/bin/bowel \
      --set MOHO_CORE "${mihomo}/bin/mihomo" \
      --prefix LD_LIBRARY_PATH : "${
        lib.makeLibraryPath [
          gtk4
          glib
          vulkan-loader
        ]
      }"
  '';

  # Tests need network access
  doCheck = false;

  passthru.updateScript = nix-update-script { };

  meta = {
    description = "Cross-platform mihomo proxy client";
    homepage = "https://bowel.dev";
    downloadPage = "https://github.com/21stware/bowel/releases";
    changelog = "https://github.com/21stware/bowel/blob/${finalAttrs.src.tag}/CHANGELOG.md";
    license = with lib.licenses; [
      (mkLicense {
        shortName = "polyformNoncommercial1_0_0";
        fullName = "PolyForm Noncommercial License 1.0.0 with bowel Packaging Exception";
        url = "https://github.com/21stware/bowel/blob/${finalAttrs.src.tag}/PACKAGING-EXCEPTION.md";
        free = false;
        redistributable = true;
      })
      mit # flag icons from circle-flags by HatScripts
      ofl # bundled fonts: Raise Sans, Jost, IBM Plex Mono
    ];
    platforms = [
      "x86_64-linux"
      "aarch64-linux"
    ];
    mainProgram = "bowel";
    maintainers = with lib.maintainers; [ zendo ];
  };
})

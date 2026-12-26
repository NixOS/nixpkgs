{
  lib,
  buildDotnetModule,
  fetchFromGitHub,
  dotnetCorePackages,
  fontconfig,
  makeFontsConf,
  dejavu_fonts,
  jellystat-ui,
  nix-update-script,
  nixosTests,
}:
buildDotnetModule (finalAttrs: {
  pname = "jellystat";
  version = "2.0.3";

  __structuredAttrs = true;
  strictDeps = true;

  src = fetchFromGitHub {
    owner = "JellyStat";
    repo = "JellyStat-API-Core";
    tag = "v${finalAttrs.version}";
    hash = "sha256-K76F9S9ttAe18k1LVAp39nbb6T6970KSf1ejBKyCCEo=";
  };

  patches = [
    # Read the backup folder from JS_BACKUP_DIR, and turn off the GitHub update
    # checks and the in-app UI updater, which writes into the Nix store.
    ./nixpkgs-paths-and-updates.patch
  ];

  projectFile = "Jellystat-API-Core.csproj";
  nugetDeps = ./deps.json;

  dotnet-sdk = dotnetCorePackages.sdk_10_0;
  dotnet-runtime = dotnetCorePackages.aspnetcore_10_0;

  executables = [ "Jellystat-API-Core" ];

  # SkiaSharp renders report exports and needs fontconfig to find fonts.
  runtimeDeps = [ fontconfig ];

  makeWrapperArgs = [
    # The Next.js UI is served from ./wwwroot, relative to the content root.
    "--chdir"
    "${placeholder "out"}/lib/jellystat"
    # Fallback fonts for report exports, like the upstream image installs.
    "--set-default"
    "FONTCONFIG_FILE"
    "${makeFontsConf { fontDirectories = [ dejavu_fonts.minimal ]; }}"
  ];

  postInstall = ''
    rm -rf $out/lib/jellystat/wwwroot
    ln -s ${finalAttrs.passthru.ui} $out/lib/jellystat/wwwroot
  '';

  postFixup = ''
    mv $out/bin/Jellystat-API-Core $out/bin/jellystat
  '';

  passthru = {
    ui = jellystat-ui;
    updateScript = nix-update-script { };
    tests = { inherit (nixosTests) jellystat; };
  };

  meta = {
    description = "Statistics app for Jellyfin and Emby";
    homepage = "https://github.com/JellyStat/Jellystat";
    changelog = "https://github.com/JellyStat/JellyStat-API-Core/releases/tag/v${finalAttrs.version}";
    license = lib.licenses.gpl3Only;
    maintainers = with lib.maintainers; [ mistyttm ];
    mainProgram = "jellystat";
    platforms = lib.platforms.linux;
  };
})

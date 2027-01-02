{
  lib,
  buildDotnetModule,
  fetchFromGitHub,
  dotnetCorePackages,
  wrapGAppsHook3,
  glib,
  glew,
  gtk3,
  libxrandr,
  libxi,
  libsecret,
  libxcursor,
  nix-update-script,
}:

buildDotnetModule (finalAttrs: {
  pname = "libation";
  version = "14.6.1";

  __structuredAttrs = true;
  strictDeps = true;

  src = fetchFromGitHub {
    owner = "LibationOrg";
    repo = "Libation";
    tag = "v${finalAttrs.version}";
    hash = "sha256-EPrdUJNco8Wk8sHA7Zl01o0LYLrm3jCIbeovXIwMZI0=";
  };

  sourceRoot = "${finalAttrs.src.name}/Source";

  dotnet-sdk = dotnetCorePackages.sdk_11_0;

  dotnet-runtime = dotnetCorePackages.runtime_11_0;

  nugetDeps = ./deps.json;

  dotnetFlags = [ "-p:PublishReadyToRun=false" ];

  projectFile = [
    "LibationAvalonia/LibationAvalonia.csproj"
    "LibationCli/LibationCli.csproj"
    "HangoverAvalonia/HangoverAvalonia.csproj"
  ];

  nativeBuildInputs = [ wrapGAppsHook3 ];

  runtimeDeps = [
    # For Avalonia UI
    glew
    libxrandr
    libxi
    libxcursor
    # For file dialogs
    gtk3
    # For web view (login dialog); loaded via P/Invoke at runtime
    glib
    # For encrypting secrets
    libsecret
  ];

  postInstall = ''
    install -Dm644 LoadByOS/LinuxConfigApp/libation_glass.svg $out/share/icons/hicolor/scalable/apps/libation.svg
    install -Dm644 LoadByOS/LinuxConfigApp/Libation.desktop $out/share/applications/libation.desktop
  '';

  # wrap manually, because we need lower case executables
  dontDotnetFixup = true;

  preFixup = ''
    wrapDotnetProgram $out/lib/libation/Libation $out/bin/libation
    wrapDotnetProgram $out/lib/libation/LibationCli $out/bin/libationcli
    wrapDotnetProgram $out/lib/libation/Hangover $out/bin/hangover
  '';

  passthru.updateScript = nix-update-script { };

  meta = {
    changelog = "https://github.com/LibationOrg/Libation/releases/tag/v${finalAttrs.version}";
    description = "Audible audiobook manager";
    homepage = "https://github.com/LibationOrg/Libation";
    license = lib.licenses.gpl3Plus;
    mainProgram = "libation";
    maintainers = with lib.maintainers; [
      tomasajt
      tebriel
      theCapypara
    ];
  };
})

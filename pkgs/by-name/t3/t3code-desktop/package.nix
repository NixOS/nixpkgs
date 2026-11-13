{
  lib,
  stdenv,
  symlinkJoin,
  makeBinaryWrapper,
  makeDesktopItem,
  desktop-file-utils,
  xdg-utils,
  electron_44,
  libicns,
  writeDarwinBundle,
  enableAzureDevOps ? false,
  enableBitbucket ? false,
  enableClaude ? false,
  enableCodex ? true,
  enableCursor ? false,
  enableCursorCli ? false,
  enableGitHub ? true,
  enableGit ? true,
  enableGitLab ? false,
  enableJujutsu ? false,
  enableOpencode ? false,
  enableResourceMonitor ? true,
  enableTelemetry ? false,
  browser ? (t3code-cli.browser or null),
  t3code-cli,
}:

let
  appName = "T3 Code (Beta)";
  electron = electron_44;
  configuredCli = t3code-cli.override {
    inherit
      enableAzureDevOps
      enableBitbucket
      enableClaude
      enableCodex
      enableCursor
      enableCursorCli
      enableGitHub
      enableGit
      enableGitLab
      enableJujutsu
      enableOpencode
      enableResourceMonitor
      enableTelemetry
      browser
      ;
  };
  t3code-unwrapped = configuredCli.unwrapped.override { enableDesktop = true; };
  desktopIcon =
    if stdenv.hostPlatform.isDarwin then
      "${t3code-unwrapped.src}/assets/prod/black-macos-1024.png"
    else
      "${t3code-unwrapped.src}/assets/prod/black-universal-1024.png";

  # symlinkJoin does not run the copyDesktopItems hook, so the entry is
  # merged into `paths` instead.
  desktopItem = makeDesktopItem {
    name = "com.t3tools.T3Code";
    desktopName = appName;
    comment = "Desktop agent harness control surface";
    exec = "t3code-desktop %U";
    terminal = false;
    icon = "t3code";
    startupWMClass = "com.t3tools.T3Code";
    categories = [ "Development" ];
    mimeTypes = [ "x-scheme-handler/t3code" ];
  };

in
symlinkJoin {
  pname = "t3code-desktop";
  inherit (t3code-unwrapped) version;
  __structuredAttrs = true;
  strictDeps = true;

  paths = [ t3code-unwrapped ] ++ lib.optionals stdenv.hostPlatform.isLinux [ desktopItem ];

  nativeBuildInputs = [
    makeBinaryWrapper
  ]
  ++ lib.optionals stdenv.hostPlatform.isDarwin [
    libicns
    writeDarwinBundle
  ];

  # Both desktop and CLI expose t3. Keep the desktop's t3 wrapper in
  # sync with the CLI's provider PATH and resource-monitor environment.
  postBuild =
    lib.optionalString (configuredCli.wrapperArgs != [ ]) ''
      wrapProgram "$out/bin/t3" ${lib.escapeShellArgs configuredCli.wrapperArgs}
    ''
    + ''
      makeWrapper ${lib.getExe electron} "$out/bin/t3code-desktop" \
        --add-flags "$out/libexec/t3code/apps/desktop" \
        --set T3CODE_SERVER_ROOT "$out/libexec/t3code" \
        --inherit-argv0 ${lib.escapeShellArgs configuredCli.wrapperArgs} \
        ${lib.optionalString stdenv.hostPlatform.isLinux ''
          --set T3CODE_DESKTOP_LAUNCHER_PATH "$out/bin/t3code-desktop" \
          --prefix PATH : ${
            lib.escapeShellArg (
              lib.makeBinPath [
                desktop-file-utils
                xdg-utils
              ]
            )
          }
        ''}
    ''
    + lib.optionalString stdenv.hostPlatform.isDarwin ''
      mkdir --parents "$out/Applications/${appName}.app/Contents/"{MacOS,Resources}
      png2icns \
        "$out/Applications/${appName}.app/Contents/Resources/t3code.icns" \
        ${desktopIcon}

      # writeDarwinBundle is a shebangless bash script; run it explicitly via
      # stdenv.shell to avoid Darwin's intermittent ENOEXEC fallback issues.
      # It links the bundle executable against $out/bin/t3code-desktop, which
      # the wrapper above must have created first.
      ${stdenv.shell} ${lib.getExe writeDarwinBundle} \
        "$out" "${appName}" t3code-desktop t3code
    ''
    + ''
      mkdir --parents \
        "$out"/share/icons/hicolor/{1024x1024,scalable}/apps
      install --mode=444 ${desktopIcon} \
        "$out"/share/icons/hicolor/1024x1024/apps/t3code.png
      install --mode=444 ${t3code-unwrapped.src}/assets/prod/logo.svg \
        "$out"/share/icons/hicolor/scalable/apps/t3code.svg
    '';

  passthru.unwrapped = t3code-unwrapped;

  meta = {
    description = "Desktop agent harness control surface";
    mainProgram = "t3code-desktop";
    inherit (t3code-unwrapped.meta)
      homepage
      downloadPage
      changelog
      license
      sourceProvenance
      maintainers
      mainDarwinApp
      platforms
      ;
  };
}

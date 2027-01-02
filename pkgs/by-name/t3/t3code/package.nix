{
  lib,
  stdenv,
  callPackage,
  chromium,
  cloudflared,
  symlinkJoin,
  makeBinaryWrapper,
  procps,
  xdg-utils,
  enableAzureDevOps ? false,
  azure-cli,
  azure-cli-extensions,
  browser ?
    if
      lib.elem stdenv.hostPlatform.system [
        "x86_64-linux"
        "aarch64-linux"
      ]
    then
      chromium
    else
      null,
  enableBitbucket ? false,
  bitbucket-cli,
  enableClaude ? false,
  claude-code,
  enableCodex ? true,
  codex,
  enableCursor ? false,
  code-cursor,
  enableCursorCli ? false,
  cursor-cli,
  enableGitHub ? true,
  gh,
  enableGit ? true,
  git,
  enableGitLab ? false,
  glab,
  enableJujutsu ? false,
  jujutsu,
  enableOpencode ? false,
  opencode,
  enableResourceMonitor ? true,
  enableTelemetry ? false,
  extraPackages ? [ ],
  t3code-unwrapped ? callPackage ./unwrapped.nix { },
  t3code-resource-monitor ? callPackage ./resource-monitor.nix { inherit t3code-unwrapped; },
}:

let
  withBrowser = browser != null;
  browserAppArmorPath =
    if browser ? browser then "${browser.browser}/libexec/chromium/chromium" else lib.getExe browser;

  runtimePackages =
    lib.optionals stdenv.hostPlatform.isLinux [ xdg-utils ]
    ++ lib.optionals enableAzureDevOps [
      (azure-cli.withExtensions [ azure-cli-extensions.azure-devops ])
    ]
    ++ lib.optionals enableBitbucket [ bitbucket-cli ]
    ++ lib.optionals enableClaude [ claude-code ]
    ++ lib.optionals enableCodex [ codex ]
    ++ lib.optionals enableCursor [ code-cursor ]
    ++ lib.optionals enableCursorCli [ cursor-cli ]
    ++ lib.optionals enableGitHub [ gh ]
    ++ lib.optionals enableGit [ git ]
    ++ lib.optionals enableGitLab [ glab ]
    ++ lib.optionals enableJujutsu [ jujutsu ]
    ++ lib.optionals enableOpencode [ opencode ]
    ++ lib.optionals stdenv.hostPlatform.isLinux [ procps ]
    ++ extraPackages;

  wrapperArgs =
    lib.optionals (runtimePackages != [ ]) [
      "--prefix"
      "PATH"
      ":"
      (lib.makeBinPath runtimePackages)
    ]
    ++ [
      # Use nixpkgs cloudflared for T3 Connect instead of downloading a copy at runtime.
      "--set-default"
      "T3CODE_CLOUDFLARED_PATH"
      (lib.getExe cloudflared)
      # Opt out by default until upstream provides a setting.
      # https://github.com/pingdotgg/t3code/issues/1397
      "--set-default"
      "T3CODE_TELEMETRY_ENABLED"
      (lib.boolToString enableTelemetry)
    ]
    # Both launchers use the separately built resource monitor.
    ++ lib.optionals enableResourceMonitor [
      "--set-default"
      "T3CODE_RESOURCE_MONITOR_PATH"
      (lib.getExe t3code-resource-monitor)
    ]
    ++ lib.optionals withBrowser [
      "--set-default"
      "T3CODE_BROWSER_PATH"
      (lib.getExe browser)
      "--set-default"
      "T3CODE_BROWSER_APPARMOR_PATH"
      browserAppArmorPath
    ];

in
symlinkJoin (finalAttrs: {
  pname = "t3code";
  inherit (t3code-unwrapped) version;
  __structuredAttrs = true;
  strictDeps = true;

  paths = [ t3code-unwrapped ];

  nativeBuildInputs = [ makeBinaryWrapper ];

  postBuild = ''
    wrapProgram "$out/bin/t3" ${lib.escapeShellArgs wrapperArgs}
    wrapProgram "$out/bin/t3code-desktop" ${lib.escapeShellArgs wrapperArgs} \
      --set-default T3CODE_DESKTOP_LAUNCHER_PATH "$out/bin/t3code-desktop"
  '';

  passthru = {
    unwrapped = t3code-unwrapped;
    resourceMonitor = t3code-resource-monitor;
  }
  // lib.optionalAttrs withBrowser {
    inherit browser;
    tests.browser = callPackage ./browser-test.nix {
      inherit browser;
      t3code = finalAttrs.finalPackage;
    };
  }
  // t3code-unwrapped.passthru;

  meta = {
    # Manually inherit so that pos works
    inherit (t3code-unwrapped.meta)
      description
      homepage
      downloadPage
      changelog
      license
      sourceProvenance
      maintainers
      mainProgram
      mainDarwinApp
      platforms
      ;
  };
})

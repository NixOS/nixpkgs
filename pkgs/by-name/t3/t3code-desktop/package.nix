{
  lib,
  stdenv,
  callPackage,
  symlinkJoin,
  makeBinaryWrapper,
  t3code-cli,
  t3code-unwrapped ? callPackage ./unwrapped.nix { cli = t3code-cli.unwrapped; },
  ...
}@args:

let
  # Forward provider and browser overrides to the bundled CLI.
  cli = t3code-cli.override (
    removeAttrs args [
      "t3code-cli"
      "t3code-unwrapped"
    ]
  );
  inherit (t3code-unwrapped) appName;
in
symlinkJoin (finalAttrs: {
  pname = "t3code-desktop";
  inherit (t3code-unwrapped) version;
  __structuredAttrs = true;
  strictDeps = true;

  paths = [
    cli
    t3code-unwrapped
  ];

  nativeBuildInputs = [ makeBinaryWrapper ];

  postBuild = ''
    wrapProgram "$out/bin/t3code-desktop" ${lib.escapeShellArgs cli.wrapperArgs} \
      --set-default T3CODE_DESKTOP_LAUNCHER_PATH "$out/bin/t3code-desktop"
  ''
  + lib.optionalString stdenv.hostPlatform.isDarwin ''
    ln -sfn "$out/bin/t3code-desktop" "$out/Applications/${appName}.app/Contents/MacOS/${appName}"
  '';

  passthru =
    removeAttrs cli.passthru [
      "wrapperArgs"
      "updateScript"
    ]
    // {
      inherit (t3code-unwrapped) captureHelpers;
      unwrapped = t3code-unwrapped;
    }
    // lib.optionalAttrs (stdenv.hostPlatform.isLinux && cli ? browser) {
      tests = cli.tests // {
        wrapper = callPackage ./wrapper-test.nix {
          desktop = finalAttrs.finalPackage;
        };
      };
    };

  meta = {
    # Prefer the standalone CLI when both packages are installed.
    priority = 6;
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

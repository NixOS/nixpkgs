{
  lib,
  coreutils,
  buildDotnetModule,
  fetchFromGitHub,
  dotnetCorePackages,
  makeWrapper,
  copyDesktopItems,
  makeDesktopItem,
  fontconfig,
  glib,
  libGL,
  xdg-utils,
  nix-update-script,
  testers,
  xvfb-run,
  inter,
}:

buildDotnetModule (finalAttrs: {
  pname = "evelens";
  version = "1.5.5";

  strictDeps = true;
  __structuredAttrs = true;

  src = fetchFromGitHub {
    owner = "aliacollins";
    repo = "EveLens";
    tag = "v${finalAttrs.version}";
    hash = "sha256-pXQuHHL4YRnSOZGqn48WgSBw/9Bs8pIWbYRFLX91uKc=";
  };

  projectFile = [ "src/EveLens.Avalonia/EveLens.Avalonia.csproj" ];
  nugetDeps = ./deps.json;
  dotnet-sdk = dotnetCorePackages.sdk_10_0_1xx;
  dotnet-runtime = dotnetCorePackages.runtime_10_0;

  nativeBuildInputs = [
    makeWrapper
    copyDesktopItems
  ];

  runtimeDeps = [
    libGL
    glib
  ];

  postPatch = ''
    # global.json pins an SDK feature band that may not be available in nixpkgs
    rm global.json

    substituteInPlace src/EveLens.Avalonia/App.axaml.cs \
      --replace-fail 'RegisterLinuxDesktopEntry();' ""

    substituteInPlace src/EveLens.Avalonia/Services/StartupRegistrationService.cs \
      --replace-fail 'SyncLinux(runAtStartup);' '{ }'
  '';

  postInstall = ''
    install -Dm644 installer/icons/evelens-256.png $out/share/icons/hicolor/256x256/apps/evelens.png
  '';

  desktopItems = [
    (makeDesktopItem {
      name = "evelens";
      exec = "EveLens";
      icon = "evelens";
      desktopName = "EveLens";
      genericName = "EVE Online Skill Planner";
      comment = finalAttrs.meta.description;
      categories = [ "Game" ];
      startupNotify = true;
    })
  ];

  postFixup = ''
    wrapProgram $out/bin/EveLens \
      --prefix PATH : ${lib.makeBinPath [ glib ]} \
      --suffix PATH : ${lib.makeBinPath [ xdg-utils ]}

    # remove wrongly created wrappers for shared objects
    rm -f $out/bin/*.so $out/bin/*.dylib
  '';

  testProjectFile = "tests/EveLens.Tests/EveLens.Tests.csproj";
  doCheck = true;
  __darwinAllowLocalNetworking = true;

  passthru = {
    updateScript = nix-update-script { };
    tests.smoke = testers.runCommand {
      name = "evelens-smoke-test";
      nativeBuildInputs = [
        coreutils
        fontconfig
        inter
        xvfb-run
      ];
      meta.timeout = 120;
      script = ''
        export HOME=$(mktemp -d)
        export FONTCONFIG_FILE=${fontconfig.out}/etc/fonts/fonts.conf

        if timeout 30s xvfb-run -a ${lib.getExe finalAttrs.finalPackage}; then
          echo "EveLens exited before the timeout" >&2
          exit 1
        else
          status=$?
          if [ "$status" -ne 124 ]; then
            echo "EveLens failed with status $status" >&2
            exit 1
          fi
        fi

        touch $out
      '';
    };
  };

  meta = {
    description = "Skill planner and character tracker for EVE Online";
    changelog = "https://github.com/aliacollins/EveLens/releases/tag/${finalAttrs.src.tag}";
    homepage = "https://github.com/aliacollins/EveLens";
    license = lib.licenses.gpl2Only;
    maintainers = with lib.maintainers; [ nivalux ];
    mainProgram = "EveLens";
  };
})

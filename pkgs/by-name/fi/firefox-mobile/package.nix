{
  lib,
  runCommand,
  fetchFromGitLab,
  firefox,
  gitUpdater,
  ...
}@args:
let
  cleanArgs = removeAttrs args [
    "lib"
    "runCommand"
    "fetchFromGitLab"
    "firefox"
    "gitUpdater"
  ];
  version = "5.5.2";
  src = fetchFromGitLab {
    domain = "gitlab.nura.eco";
    owner = "nura";
    repo = "mobile-config-firefox";
    tag = version;
    hash = "sha256-XxOLkTyEYTfdK55dsfZOL8GguHv/6JdmAv2xwcoaxDY=";
  };
  mobileConfigDir = runCommand "mobile-config-firefox" { } ''
    mkdir -p $out
    cp -r ${src}/src/modules/. $out/
    cp -r ${src}/src/themes $out/
  '';

  mobileConfigAutoconfig = runCommand "mobile-config-autoconfig.js" { } ''
    substitute ${src}/src/mobile-config-autoconfig.js $out \
      --replace-fail "/usr/lib/mobile-config-firefox" "${mobileConfigDir}"
  '';

  mobileConfigPrefs = runCommand "mobile-config-prefs.js" { } ''
    # Remove the autoconfig setup lines since we handle that through extraPrefsFiles
    grep -v "general.config.filename" ${src}/src/mobile-config-prefs.js | \
    grep -v "general.config.obscure_value" | \
    grep -v "general.config.sandbox_enabled" > $out
  '';
in
(firefox.override (
  prev:
  (
    cleanArgs
    // {
      pname = "firefox-mobile";

      extraPrefsFiles =
        (prev.extraPrefsFiles or [ ])
        ++ (cleanArgs.extraPrefsFiles or [ ])
        ++ [
          mobileConfigAutoconfig
          mobileConfigPrefs
        ];

      extraPoliciesFiles =
        (prev.extraPoliciesFiles or [ ])
        ++ (cleanArgs.extraPoliciesFiles or [ ])
        ++ [
          "${src}/src/policies.json"
        ];
    }
  )
)).overrideAttrs
  (prev: {
    desktopItem = prev.desktopItem.override (prevDesktop: {
      extraConfig = (prevDesktop.extraConfig or { }) // {
        X-Purism-FormFactor = "Workstation;Mobile;";
      };
    });

    # Override position for updateScript
    pos = __curPos;

    passthru = (prev.passthru or { }) // {
      inherit src version;
      updateScript = gitUpdater { };
    };

    meta = (prev.meta or { }) // {
      description = "Mobile and privacy friendly configuration for Firefox";
      maintainers = (prev.meta.maintainers or [ ]) ++ (with lib.maintainers; [ ungeskriptet ]);
      homepage = "https://gitlab.nura.eco/nura/mobile-config-firefox";
    };
  })

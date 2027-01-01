{
  buildDotnetModule,
  dotnetCorePackages,
  lib,
  newScope,
  nix-update-script,
  stdenvNoCC,
  unzip,
}:
let
  mkPlugin = lib.extendMkDerivation {
    constructDrv = buildDotnetModule;
    extendDrvArgs =
      _:
      {
        strictDeps ? true,
        __structuredAttrs ? true,
        dotnet-sdk ? dotnetCorePackages.sdk_10_0,
        dotnet-runtime ? dotnetCorePackages.runtime_10_0,
        ...
      }:
      {
        inherit
          strictDeps
          __structuredAttrs
          dotnet-sdk
          dotnet-runtime
          ;
        passthru.updateScript = nix-update-script { };
      };
  };

  /**
    Example:
      pkgs.jellyfinPlugins.mkPluginFromZip {
        pname = "jellyfin-plugin-webhook";
        version = "22.0.0.0";
        src = fetchurl {
          url = "https://repo.jellyfin.org/files/plugin/webhook/webhook_22.0.0.0.zip";
          hash = "sha256-BdLMYKPHAhY71M24eCjyPyWXxEmkl92E3gWVQWNjElk=";
        };
      }
  */
  mkPluginFromZip =
    {
      pname,
      version,
      src,
    }:
    stdenvNoCC.mkDerivation {
      inherit pname version src;

      strictDeps = true;
      __structuredAttrs = true;

      nativeBuildInputs = [ unzip ];

      dontUnpack = true;
      dontBuild = true;

      installPhase = ''
        runHook preInstall

        mkdir -p "$out/lib/${pname}"
        unzip "$src" -d "$out/lib/${pname}"

        runHook postInstall
      '';

      meta.description = "Jellyfin plugin";
    };

  scope = lib.makeScope newScope (
    self:
    (lib.packagesFromDirectoryRecursive {
      inherit (self) callPackage;
      directory = ./plugins;
    })
    // {
      inherit mkPlugin mkPluginFromZip;
    }
  );
in
scope

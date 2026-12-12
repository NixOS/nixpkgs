{
  lib,
  stdenv,
  buildDotnetModule,
  fetchFromGitHub,
  dotnetCorePackages,
  copyDesktopItems,
  makeDesktopItem,
  imagemagick,
  cimgui,
  libsteam_api,
  sqlite,
  libbass,
  libbass_fx,
  SDL2,
  libgdiplus,
  openal,
  desktopToDarwinBundle,
  xmlstarlet,
  autoPatchelfHook,
  useBundledSteamworks ? true,
}:

buildDotnetModule (finalAttrs: {
  pname = "quaver";
  version = "1.7.2.0";

  src = fetchFromGitHub {
    owner = "Quaver";
    repo = "Quaver";
    tag = finalAttrs.version;
    # not using fetchSubmodules = true because the optional Quaver.Server.Client submodule is private
    postCheckout = ''
      submodules=()
      while read -r moduleKey modulePath; do
        if [[ "$modulePath" != Quaver.Server.Client ]]; then
          submodules+=("$modulePath")
        fi
      done < <(git -C "$out" config --file "$out/.gitmodules" --get-regexp 'submodule\..*\.path')
      if (( ''${#submodules[@]} )); then
        git -C "$out" submodule update --init --recursive --checkout -j ''${NIX_BUILD_CORES:-1} --progress --depth 1 -- \
          "''${submodules[@]}"
      fi
    '';
    hash = "sha256-zXkhlLzfVUO4sF6BHNZIX8IFSS0E4CuleqAmMAYbeyE=";
  };

  __structuredAttrs = true;
  strictDeps = true;

  patches = [
    # Put data in a writable location (~/.local/share) instead of the installation directory
    # https://github.com/Quaver/Wobble/pull/171
    ./writable-path.patch

    # Tell Steamworks API the app id by steam_appid.txt
    ./steam-appid.patch
  ];

  postPatch = ''
    substituteInPlace Quaver/Quaver.csproj Quaver.Shared/Quaver.Shared.csproj \
      Wobble/Wobble/Wobble.csproj Wobble/Wobble.Extended/Wobble.Extended.csproj \
      --replace-fail '>net8.0<' '>net10.0<'

    # Native libraries are supplied by Nixpkgs.
    substituteInPlace Quaver/Program.cs Wobble/Wobble/WobbleGame.cs \
      --replace-fail 'NativeAssemblies.Copy();' ""
    rm -r Wobble/Wobble/{x64,x86}
    rm Wobble/Wobble/*.dylib
    rm Quaver.Shared/{steam_api.dll,steam_api64.dll,steam_api.lib,steam_api64.lib}
    ${lib.optionalString (!useBundledSteamworks) "rm Quaver.Shared/libsteam_api.{so,dylib}"}

    rm Wobble/MonoGame.Framework.dll
    ln -s ${finalAttrs.passthru.monogame}/lib/monogame-quaver/MonoGame.Framework.dll Wobble/MonoGame.Framework.dll

    # Have to set this because we set versionForDotnet="" in preBuild
    substituteInPlace Quaver/Quaver.csproj --replace-fail '<Version>0.0.0</Version>' '<Version>${finalAttrs.version}</Version>'
  '';

  nativeBuildInputs =
    lib.optionals stdenv.hostPlatform.isLinux (
      [
        copyDesktopItems
        imagemagick
      ]
      ++ lib.optional useBundledSteamworks autoPatchelfHook
    )
    ++ lib.optional stdenv.hostPlatform.isDarwin desktopToDarwinBundle;

  projectFile = "Quaver/Quaver.csproj";
  nugetDeps = ./deps.json;
  dotnet-sdk = dotnetCorePackages.sdk_10_0;
  dotnet-runtime = dotnetCorePackages.runtime_10_0;

  preBuild = ''
    # Otherwise the assembly version of MonoGame.Framework.dll will be incorrect.
    versionForDotnet=
  '';

  executables = [ "Quaver" ];

  runtimeDeps = [
    finalAttrs.passthru.cimgui
    libbass
    libbass_fx
    SDL2
    libgdiplus
    openal
  ]
  ++ lib.optional (!useBundledSteamworks) libsteam_api;

  # buildDotnetModule only sets LD_LIBRARY_PATH for runtimeDeps
  # https://github.com/NixOS/nixpkgs/issues/530072#issuecomment-4929467982
  makeWrapperArgs = lib.optionals stdenv.hostPlatform.isDarwin [
    "--prefix"
    "DYLD_LIBRARY_PATH"
    ":"
    "${placeholder "out"}/lib/quaver:${lib.makeLibraryPath finalAttrs.runtimeDeps}"
  ];

  postInstall = ''
    # Remove native assets copied from NuGet and use the packaged libraries instead.
    for lib in $out/lib/quaver/*${stdenv.hostPlatform.extensions.sharedLibrary}; do
      if [[ $lib != $out/lib/quaver/libsteam_api${stdenv.hostPlatform.extensions.sharedLibrary} ]]; then
        rm $lib
      fi
    done
    rm $out/lib/quaver/quaver.sh

    # Replace bundled libcimgui
    ln -s ${lib.getLib finalAttrs.passthru.cimgui}/lib/libcimgui${stdenv.hostPlatform.extensions.sharedLibrary} $out/lib/quaver/

    ${lib.optionalString (!useBundledSteamworks) ''
      # Replace bundled libsteam_api
      rm $out/lib/quaver/libsteam_api${stdenv.hostPlatform.extensions.sharedLibrary}
      ln -s ${lib.getLib libsteam_api}/lib/libsteam_api${stdenv.hostPlatform.extensions.sharedLibrary} $out/lib/quaver/
    ''}

    # Replace bundled MonoGame
    rm $out/lib/quaver/MonoGame.Framework.dll
    ln -s ${finalAttrs.passthru.monogame}/lib/monogame-quaver/MonoGame.Framework.dll $out/lib/quaver/

    # SQLitePCLRaw uses the e_sqlite3 name for the standard SQLite API.
    ln -s ${lib.getLib sqlite}/lib/libsqlite3${stdenv.hostPlatform.extensions.sharedLibrary} \
      $out/lib/quaver/libe_sqlite3${stdenv.hostPlatform.extensions.sharedLibrary}

    install -Dm644 LICENSE $out/share/doc/quaver/LICENSE
    install -Dm644 Wobble/LICENSE $out/share/doc/quaver/LICENSE-Wobble
    install -Dm644 ${finalAttrs.passthru.monogame}/share/doc/monogame-quaver/LICENSE.txt $out/share/doc/quaver/LICENSE-MonoGame.txt
    install -Dm644 Quaver.Resources/LICENSE.md $out/share/doc/quaver/LICENSE-assets.md

    for size in 16 32 48 64 128 256 512; do
      mkdir -p $out/share/icons/hicolor/''${size}x$size/apps
      magick Quaver/Icon.bmp -background none -gravity center \
        -extent "%[fx:w>h?w:h]x%[fx:w>h?w:h]" -resize ''${size}x$size \
        $out/share/icons/hicolor/''${size}x$size/apps/quaver.png
    done
  '';

  dontAutoPatchelf = true;

  postFixup =
    lib.optionalString (stdenv.hostPlatform.isLinux && useBundledSteamworks) ''
      autoPatchelf $out/lib/quaver/libsteam_api.so
    ''
    + lib.optionalString stdenv.hostPlatform.isDarwin ''
      # MonoGame looks for the SDL2 name used by upstream's macOS builds.
      ln -s ${lib.getLib SDL2}/lib/libSDL2.dylib $out/lib/quaver/libSDL2-2.0.0.dylib
    '';

  desktopItems = lib.optionals stdenv.hostPlatform.isLinux [
    (makeDesktopItem {
      name = "quaver";
      exec = "Quaver %U";
      comment = "Community-driven and open-source competitive vertical scrolling rhythm game";
      icon = "quaver";
      desktopName = "Quaver";
      categories = [
        "Game"
        "Music"
      ];
      mimeTypes = [ "x-scheme-handler/quaver" ];
    })
  ];

  passthru = {
    # The cimgui ABI must match Wobble's ImGui.NET dependency.
    cimgui = cimgui.overrideAttrs {
      version = "1.91.0";

      src = fetchFromGitHub {
        owner = "cimgui";
        repo = "cimgui";
        rev = "35a4e8f8932c6395156ffacee288b9c30e50cb63";
        fetchSubmodules = true;
        hash = "sha256-04WXNKKtisy69g+XjYQitIIW2SB7cKViwTRelIb9CkQ=";
      };

      passthru.updateScript = null;
    };

    # Quaver does not check out MonoGame's source; Wobble ships a prebuilt DLL.
    monogame = buildDotnetModule {
      pname = "monogame-quaver";
      version = "3.8.0.1641";

      src = fetchFromGitHub {
        owner = "Quaver";
        repo = "MonoGame";
        rev = "46652b8315e688f9d38c8e0fbce83026d310a686";
        # not using fetchSubmodules = true because the submodule ThirdParty/Dependencies contains prebuilt native libraries
        postCheckout = ''
          git -C $out submodule update --init --recursive --checkout -j ''${NIX_BUILD_CORES:-1} --progress --depth 1 -- \
            ThirdParty/NVorbis ThirdParty/SDL_GameControllerDB \
            ThirdParty/StbImageSharp ThirdParty/StbImageWriteSharp
        '';
        hash = "sha256-UHZipMLrh/7jTICHSc9cWzmG8Tc0KwTqkJrRo/t1bQI=";
      };

      __structuredAttrs = true;
      strictDeps = true;

      nativeBuildInputs = [ xmlstarlet ];

      postPatch = ''
        rm .config/dotnet-tools.json
        substituteInPlace MonoGame.Framework/MonoGame.Framework.DesktopGL.csproj \
          --replace-fail '<TargetFramework>netstandard2.0</TargetFramework>' '<TargetFramework>net10.0</TargetFramework>'
        xmlstarlet ed --inplace \
          --delete '//PackageReference[@Include="Microsoft.NETFramework.ReferenceAssemblies"]' \
          --delete '//Content[contains(@Include, "Dependencies")]' \
          MonoGame.Framework/MonoGame.Framework.DesktopGL.csproj
      '';

      projectFile = "MonoGame.Framework/MonoGame.Framework.DesktopGL.csproj";
      nugetDeps = ./deps.json;
      dotnet-sdk = dotnetCorePackages.sdk_10_0;
      executables = [ ];
      dontPublish = true;

      installPhase = ''
        runHook preInstall

        install -Dm644 Artifacts/MonoGame.Framework/DesktopGL/Release/net10.0/$dotnetRuntimeIds/MonoGame.Framework.dll \
          $out/lib/monogame-quaver/MonoGame.Framework.dll
        install -Dm644 LICENSE.txt $out/share/doc/monogame-quaver/LICENSE.txt

        runHook postInstall
      '';

      meta = {
        description = "Quaver's fork of the MonoGame framework";
        homepage = "https://github.com/Quaver/MonoGame";
        license = lib.licenses.mspl;
        inherit (finalAttrs.meta) maintainers platforms;
      };
    };

    updateScript = ./update.py;
  };

  meta = {
    description = "Community-driven competitive vertical scrolling rhythm game";
    homepage = "https://quavergame.com";
    changelog = "https://github.com/Quaver/Quaver/releases/tag/${finalAttrs.src.tag}";
    license = with lib.licenses; [
      mpl20
      mit # Wobble
      mspl # MonoGame
      cc-by-nc-40 # game assets
      unfree # Quaver.Server.Client.dll
    ];
    sourceProvenance =
      with lib.sourceTypes;
      [
        fromSource
        binaryBytecode # NuGet dependencies and Quaver.Server.Client.dll
      ]
      ++ lib.optional useBundledSteamworks binaryNativeCode;
    maintainers = with lib.maintainers; [ ulysseszhan ];
    platforms = lib.platforms.unix;
    mainProgram = "Quaver";
  };
})

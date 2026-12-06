{
  lib,
  stdenv,
  stdenvNoCC,
  obs-studio,
  symlinkJoin,
  makeWrapper,
  makeBinaryWrapper,
}:

{
  plugins ? [ ],
}:

let
  # Some plugins needs extra environment, see obs-gstreamer for an example.
  pluginArguments = lib.lists.concatMap (plugin: plugin.obsWrapperArguments or [ ]) plugins;
in
if stdenv.hostPlatform.isDarwin then
  # OBS.app, which starts OBS with the plugins' bundles
  # (lib/obs-plugins/*.plugin) in OBS_PLUGINS_PATH. OBS loads its own modules
  # from the bundle it runs from, which has copies of obs-studio's
  # executables and links to the rest of its bundle.
  stdenvNoCC.mkDerivation {
    name = "wrapped-${obs-studio.name}";

    nativeBuildInputs = [ makeBinaryWrapper ];

    dontUnpack = true;
    # The executables are copied as they are, signed.
    dontFixup = true;

    installPhase = ''
      runHook preInstall

      original=${obs-studio}/Applications/OBS.app
      app=$out/Applications/OBS.app
      mkdir -p $app/Contents/MacOS $out/lib/obs-plugins $out/bin
      for entry in $original/Contents/*; do
        case ''${entry##*/} in
          MacOS | Info.plist) ;;
          *) ln -s $entry $app/Contents/ ;;
        esac
      done
      cp $original/Contents/MacOS/* $app/Contents/MacOS/
      ${lib.concatMapStrings (plugin: ''
        ln -s ${plugin}/lib/obs-plugins/*.plugin $out/lib/obs-plugins/
      '') plugins}

      # CEF finds its helpers (OBS Helper.app) by the name of the running
      # executable, so OBS keeps its name, and the bundle starts the wrapper.
      sed '/<key>CFBundleExecutable<\/key>/{n;s/>OBS</>OBS Studio</;}' \
        $original/Contents/Info.plist > $app/Contents/Info.plist
      makeBinaryWrapper $app/Contents/MacOS/OBS "$app/Contents/MacOS/OBS Studio" \
        ${lib.concatStringsSep " " (
          [ "--set OBS_PLUGINS_PATH $out/lib/obs-plugins" ] ++ lib.lists.unique pluginArguments
        )}
      ln -s "../Applications/OBS.app/Contents/MacOS/OBS Studio" $out/bin/obs

      runHook postInstall
    '';

    inherit (obs-studio) meta;
    passthru = obs-studio.passthru // {
      unwrapped = obs-studio;
    };
  }
else
  symlinkJoin {
    name = "wrapped-${obs-studio.name}";

    nativeBuildInputs = [ makeWrapper ];
    paths = [ obs-studio ] ++ plugins;

    postBuild =
      let
        pluginsJoined = symlinkJoin {
          name = "obs-studio-plugins";
          paths = plugins;
        };

        wrapCommandLine = [
          "wrapProgram"
          "$out/bin/obs"
          # Plugins in the new layout, see below
          ''--set OBS_PLUGINS_PATH "$out/lib/obs-studio-plugins"''
          # Plugins in the legacy layout (lib/obs-plugins/<plugin>.so)
          ''--set OBS_LEGACY_PLUGINS_PATH "${pluginsJoined}/lib/obs-plugins"''
          ''--set OBS_LEGACY_PLUGINS_DATA_PATH "${pluginsJoined}/share/obs/obs-plugins"''
        ]
        ++ lib.lists.unique pluginArguments;
      in
      # Plugins in the new layout install lib/obs-modules/plugins/<plugin>.so
      # and share/obs/obs-modules/plugins/<plugin>, but OBS_PLUGINS_PATH
      # expects <plugin>/<plugin>.so and <plugin>/data
      ''
        mkdir -p $out/lib/obs-studio-plugins
        for module in ${pluginsJoined}/lib/obs-modules/plugins/*.so; do
          [ -e "$module" ] || continue
          name=$(basename "$module" .so)
          mkdir "$out/lib/obs-studio-plugins/$name"
          ln -s "$module" "$out/lib/obs-studio-plugins/$name/$name.so"
          data="${pluginsJoined}/share/obs/obs-modules/plugins/$name"
          if [ -d "$data" ]; then
            ln -s "$data" "$out/lib/obs-studio-plugins/$name/data"
          fi
        done

        ${lib.concatStringsSep " " wrapCommandLine}

        # Remove unused obs-plugins dir to not cause confusion
        rm -rf $out/share/obs/obs-plugins
        # Leave some breadcrumbs
        echo 'Plugins are at ${pluginsJoined}/share/obs/obs-plugins' > $out/share/obs/obs-plugins-README
      '';

    inherit (obs-studio) meta;
    passthru = obs-studio.passthru // {
      passthru.unwrapped = obs-studio;
    };
  }

{
  lib,
  stdenv,
  unzip,
  jdk25,
  gradle_9,
  ghidra,
}:

let
  jdk = jdk25;
  gradle = gradle_9;
  metaCommon =
    oldMeta:
    oldMeta
    // {
      maintainers =
        (oldMeta.maintainers or [ ])
        ++ (with lib.maintainers; [
          vringar
          ivyfanchiang
        ]);
      platforms = oldMeta.platforms or ghidra.meta.platforms;
    };

  # Ghidra looks up native bins in os/<platform_name>.
  # This reproduces the mapping so extensions can reuse it.
  # See Ghidra/Framework/Generic/src/main/java/ghidra/framework/Platform.java
  ghidraPlatforms = {
    x86_64-linux = "linux_x86_64";
    aarch64-linux = "linux_arm_64";
    aarch64-darwin = "mac_arm_64";
  };

  buildGhidraExtension = lib.extendMkDerivation {
    constructDrv = stdenv.mkDerivation;
    extendDrvArgs =
      finalAttrs:
      {
        pname,
        nativeBuildInputs ? [ ],
        meta ? { },
        ...
      }@args:
      {
        # Needed to run gradle on darwin
        __darwinAllowLocalNetworking = true;
        env = lib.optionalAttrs stdenv.hostPlatform.isDarwin {
          JAVA_TOOL_OPTIONS = "-Djava.net.preferIPv4Stack=true";
        };

        nativeBuildInputs = nativeBuildInputs ++ [
          unzip
          jdk
          gradle
        ];

        preBuild = ''
          # Set project name, otherwise defaults to directory name
          echo -e '\nrootProject.name = "${pname}"' >> settings.gradle
          # A config directory needs to exist when ghidra's GHelpBuilder is run
          export XDG_CONFIG_HOME="''${XDG_CONFIG_HOME:-$(mktemp -d)}"
          ${args.preBuild or ""}
        '';

        gradleBuildTask = args.gradleBuildTask or "buildExtension";
        gradleFlags = args.gradleFlags or [ ] ++ [ "-PGHIDRA_INSTALL_DIR=${ghidra}/lib/ghidra" ];

        installPhase =
          args.installPhase or ''
            runHook preInstall

            mkdir -p $out/lib/ghidra/Ghidra/Extensions
            unzip -d $out/lib/ghidra/Ghidra/Extensions dist/*.zip

            # Prevent attempted creation of plugin lock files in the Nix store.
            for i in $out/lib/ghidra/Ghidra/Extensions/*; do
              touch "$i/.dbDirLock"
            done

            runHook postInstall
          '';

        meta = metaCommon meta;
      };
  };

  buildGhidraScripts = lib.extendMkDerivation {
    constructDrv = stdenv.mkDerivation;
    extendDrvArgs =
      finalAttrs:
      {
        pname,
        meta ? { },
        ...
      }@args:
      {
        installPhase = ''
          runHook preInstall

          GHIDRA_HOME=$out/lib/ghidra/Ghidra/Extensions/${pname}
          mkdir -p $GHIDRA_HOME
          cp -r . $GHIDRA_HOME/ghidra_scripts

          touch $GHIDRA_HOME/Module.manifest
          cat <<'EOF' > extension.properties
          name=${pname}
          description=${meta.description or ""}
          author=
          createdOn=
          version=${lib.getVersion ghidra}

          EOF

          runHook postInstall
        '';

        meta = metaCommon meta;
      };
  };
in
{
  inherit buildGhidraExtension buildGhidraScripts ghidraPlatforms;
}

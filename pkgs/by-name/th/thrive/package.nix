{
  lib,
  stdenv,
  fetchFromGitHub,
  fetchpatch,
  godot_4_7-mono,
  dotnet-sdk_10,
  dotnet-runtime_10,
  dotnetCorePackages,
  writableTmpDirAsHomeHook,
  autoPatchelfHook,
  makeWrapper,
  ouch,
  cmake,
  python3Minimal,
  alsa-lib,
  libGL,
  libpulseaudio,
  libx11,
  libxcursor,
  libxext,
  libxfixes,
  libxi,
  libxinerama,
  libxkbcommon,
  libxrandr,
  libxrender,
  libdecor,
  wayland,
  udev,
  vulkan-loader,
  nix-update-script,
}:

let
  godot = godot_4_7-mono.overrideAttrs {
    dotnet-sdk = dotnet-sdk_10;
  };

  dotnetRoot = "${dotnet-runtime_10}/share/dotnet";

  # AVX only exists on x86-64 Linux here. macOS and ARM can only use the non-AVX libraries.
  buildsAvx = stdenv.hostPlatform.isLinux && stdenv.hostPlatform.isx86_64;

  # The exported executable has no RUNPATH for libraries loaded by Godot's
  # display drivers through dlopen (X11, Wayland, and EGL).
  linuxRuntimeLibs = [
    alsa-lib
    libGL
    libpulseaudio
    libx11
    libxcursor
    libxext
    libxfixes
    libxi
    libxinerama
    libxkbcommon
    libxrandr
    libxrender
    libdecor
    wayland
    udev
    vulkan-loader
  ];
in
stdenv.mkDerivation (
  dotnetCorePackages.addNuGetDeps
    {
      nugetDeps = ./deps.json;
      overrideFetchAttrs = old: {
        nativeBuildInputs = lib.remove godot old.nativeBuildInputs;
        dontBuild = false;
        buildPhase = ''
          dotnet restore
        '';
      };
    }
    (finalAttrs: {
      pname = "thrive";
      version = "1.9.0";

      __structuredAttrs = true;
      strictDeps = true;

      src = fetchFromGitHub {
        owner = "Revolutionary-Games";
        repo = "Thrive";
        tag = "v${finalAttrs.version}";
        fetchSubmodules = true;
        fetchLFS = true;
        hash = "sha256-48Lo84hx8/gtpovUqNzfE/WJPMbBAu7MEa1n7HE7URo=";
      };

      nativeBuildInputs = [
        godot
        dotnet-sdk_10
        makeWrapper
        ouch
        cmake
        python3Minimal
        writableTmpDirAsHomeHook
      ]
      ++ lib.optionals stdenv.hostPlatform.isLinux [ autoPatchelfHook ];

      buildInputs = lib.optionals stdenv.hostPlatform.isLinux (map lib.getLib linuxRuntimeLibs);

      dontUseCmakeConfigure = true;

      patches = [
        # Fixes compiling the native libraries with GCC
        (fetchpatch {
          url = "https://github.com/Revolutionary-Games/Thrive/commit/301e16bd6b7509c8861e72c9d9dddb6edcdf07b5.patch";
          hash = "sha256-PBkU75RxWMOL+gNITTUq0/KUgH7h636Ljw6Sesh3SlI=";
        })
        # Fixes compiling the native libraries for ARM Linux and Apple clang
        (fetchpatch {
          url = "https://github.com/Revolutionary-Games/Thrive/commit/f48e9c514d7d9067226032c27039c99d2bce257f.patch";
          hash = "sha256-fZ448w1e3rHcqG7GgxOcEtmE5XnCRKCbghHQIFc8fBs=";
        })
      ];

      postPatch =
        let
          revisionJSON = builtins.toJSON {
            Commit = finalAttrs.src.tag;
            Branch = "master";
            # Stand-in time
            BuiltAt = "2000-01-01T00:00:00Z";
            DevBuild = false;
          };
        in
        ''
          printf '<?xml version="1.0" encoding="utf-8"?>\n<configuration>\n</configuration>\n' > NuGet.Config

          # Simulate Git
          mkdir --parents simulation_parameters
          printf '%s\n' '${revisionJSON}' > simulation_parameters/revision.json

          # Remove hardcoded LLD (more durable to let nix link)
          substituteInPlace CMakeLists.txt --replace-fail '-fuse-ld=lld' ""

          # Replicate Scripts/PackageTool.cs export-only project settings and keep
          # ThriveScriptsShared intermediate C# build outputs out of Thrive.pck.
          substituteInPlace project.godot \
            --replace-fail '[rendering]' $'[rendering]\n\nenvironment/defaults/default_clear_color=Color(0, 0, 0, 1)'
          substituteInPlace export_presets.cfg \
            --replace-fail 'Scripts/*,' 'Scripts/*, ThriveScriptsShared/bin/*, ThriveScriptsShared/obj/*,'
        ''
        + lib.optionalString (stdenv.hostPlatform.isLinux && stdenv.hostPlatform.isAarch64) ''
          # Remove the hardcodes (I guess it hasn't been tested for arm?)
          substituteInPlace export_presets.cfg \
            --replace-fail 'export_path="builds/Thrive.x86_64"' 'export_path="builds/Thrive.arm64"' \
            --replace-fail 'binary_format/architecture="x86_64"' 'binary_format/architecture="arm64"'

          # ARM hardware uses ETC2/ASTC texture compression, which the preset
          # disables by default; without it the exported pck has no compressed
          # textures and loading them fails at runtime.
          substituteInPlace export_presets.cfg \
            --replace-fail 'texture_format/etc2_astc=false' 'texture_format/etc2_astc=true'

          # Upstream leaves the arm64 GDExtension entries disabled with an .arm64 suffix.
          substituteInPlace lib/thrive_extension.gdextension \
            --replace-fail '# linux.debug.arm64 = "res://lib/debug/libthrive_extension_without_avx.arm64.so"' \
              'linux.debug.arm64 = "res://lib/debug/libthrive_extension_without_avx.so"' \
            --replace-fail '# linux.release.arm64 = "res://lib/libthrive_extension_without_avx.arm64.so"' \
              'linux.release.arm64 = "res://lib/libthrive_extension_without_avx.so"'

          # The CPU feature check is x86-only; use the compatibility library on
          # ARM like on macOS so the game doesn't refuse to start.
          substituteInPlace src/native/interop/NativeInterop.cs \
            --replace-fail 'if (OperatingSystem.IsMacOS())' \
              'if (OperatingSystem.IsMacOS() || RuntimeInformation.ProcessArchitecture == Architecture.Arm64)' \
            --replace-fail 'GD.Print("Mac detected so skipping CPU check and not trying to use AVX");' \
              'GD.Print("Non-x86 CPU detected so skipping CPU check and not trying to use AVX");'
        ''
        + ''
          # Nix only builds release native libraries (--debug false), so point all
          # debug GDExtension entries at res://lib/ for Godot's editor pass during export.
          substituteInPlace lib/thrive_extension.gdextension \
            --replace-quiet '"res://lib/debug/' '"res://lib/'
        ''
        + lib.optionalString stdenv.hostPlatform.isDarwin ''
          substituteInPlace third_party/JoltPhysics/Jolt/Compute/MTL/ComputeSystemMTL.mm --replace-fail MTLPipelineOptionBindingInfo MTLPipelineOptionArgumentInfo
        '';

      # Build native C++ libraries
      preBuild = ''
        # Doesn't seem to respect even NativeBuildInputs unless we do this
        mkdir --parents "$NIX_BUILD_TOP/bin"
        ln --symbolic "${lib.getExe godot}" "$NIX_BUILD_TOP/bin/godot"
        export PATH="$NIX_BUILD_TOP/bin:$PATH"

        export DOTNET_ROOT="${dotnetRoot}"
        # Both variants are needed, since the game falls back to the non-AVX library on CPUs without AVX
        prepareApiFile="--prepare-api-file"
        for variant in ${lib.optionalString buildsAvx "avx "}no-avx; do
          extraFlag=""
          [ "$variant" = "no-avx" ] && extraFlag="--disable-avx"
          dotnet run --project Scripts -- native Build Install \
            $prepareApiFile \
            $extraFlag \
            --debug false \
            --compiler "$CXX" \
            --c-compiler "$CC"
          prepareApiFile=""
        done
      '';

      buildPhase =
        let
          inherit (stdenv.hostPlatform) isLinux isDarwin;
          exportTemplates = godot.export-templates-bin + "/share/godot/export_templates";

          godotDataDir =
            if isLinux then "$HOME/.local/share/godot" else "$HOME/Library/Application Support/Godot";

          exportPreset = if isLinux then "Linux/X11" else "Mac OSX";
          exportOutput = if isLinux then "Thrive.${stdenv.hostPlatform.linuxArch}" else "Thrive.zip";

          dotnetRid = dotnetCorePackages.systemToDotnetRid stdenv.hostPlatform.system;
        in
        ''
          shopt -s globstar
          runHook preBuild

          mkdir --parents "${godotDataDir}"
          rm --recursive --force "${godotDataDir}/export_templates"
          ln --symbolic --force --no-dereference "${exportTemplates}" "${godotDataDir}/export_templates"

          # Compile the Debug C# assembly before exporting: Godot's editor pass loads it
          # to validate C# autoloads, custom [Signal] delegates, and bound-argument signal
          # connections while packing scenes into Thrive.pck.
          dotnet build Thrive.csproj

          # Publish the ExportRelease build (excluding test/gdUnit4 assemblies) without
          # --self-contained so the game links dynamically against dotnet-runtime_10.
          dotnet publish Thrive.csproj \
            --configuration ExportRelease \
            --runtime ${dotnetRid} \
            --no-self-contained \
            --output builds/publish

          mkdir --parents builds
          godot --headless --export-release "${exportPreset}" "builds/${exportOutput}" ${lib.optionalString isDarwin "&& ouch --yes decompress builds/Thrive.zip --dir builds"}

          # .NET's DllImport resolves against filesystem paths, not the PCK.
          # Collect all platform native libraries from the build tree and create
          # unadorned symlinks so DllImport("thrive_native") etc. work.
          mkdir --parents builds/native

          ext="${stdenv.hostPlatform.extensions.sharedLibrary}"
          for filepath in native_libs/**/*"''${ext}"; do
            # Protect against empty matches
            [ -e "$filepath" ] || continue

            cp -v --remove-destination "$filepath" builds/native/

            # Unadorned names are for the AVX library when it exists, so only fall back to the non-AVX library
            # when there isn't one
            base="''${filepath##*/}"
            if [[ "$base" == *"_without_avx''${ext}" ]]; then
              unadorned="''${base%"_without_avx''${ext}"}''${ext}"
              [ -e "builds/native/$unadorned" ] || ln --symbolic "$base" "builds/native/$unadorned"
            fi
          done

          runHook postBuild
        '';

      installPhase = ''
        runHook preInstall
      ''
      + lib.optionalString stdenv.hostPlatform.isDarwin ''
        bundleRoot="$out/Applications/Thrive.app"
        macAppRoot="$bundleRoot/Contents"
        macDir="$macAppRoot/MacOS"
        thriveBin="$macDir/Thrive"
        thriveReal="$macDir/thrive-real"
        dataDir="$macAppRoot/Resources/data_Thrive_macos_arm64"

        install --directory "$out/Applications" "$out/bin"
        cp --recursive builds/Thrive.app "$out/Applications/Thrive.app"

        mkdir --parents "$dataDir"
        cp --archive builds/publish/* "$dataDir/"
        cp --archive --dereference "${godot}/libexec/GodotSharp/Api/Release/"* "$dataDir/"

        # hostfxr is dlopen'd from the assembly data dir, not via DOTNET_ROOT
        cp --archive --dereference "${dotnetRoot}"/host/fxr/*/libhostfxr${stdenv.hostPlatform.extensions.sharedLibrary} "$dataDir/"

        # hostfxr resolves shared/Microsoft.NETCore.App/ relative to .app bundle root
        mkdir --parents "$bundleRoot/shared/Microsoft.NETCore.App"
        ln --symbolic --force "${dotnetRoot}/shared/Microsoft.NETCore.App/"*/ "$bundleRoot/shared/Microsoft.NETCore.App/"

        # runtimeconfig may reference 10.0.0; alias the actual version
        ln --symbolic --force "$(basename "${dotnetRoot}"/shared/Microsoft.NETCore.App/*/)" \
          "$bundleRoot/shared/Microsoft.NETCore.App/10.0.0"

        for file in builds/native/*; do
          install -D --mode 644 "$file" "$macDir/$(basename "$file")"
          cp --archive --dereference "$file" "$dataDir/"
        done

        # Godot loads the .pck from beside the real binary, not the wrapper.
        mv "$thriveBin" "$thriveReal"
        ln --symbolic --force ../Resources/Thrive.pck "$thriveReal.pck"

        # Wrap both with proper DOTNET_ROOT
        for thriveWrapper in "$thriveBin" "$out/bin/thrive"; do
          makeWrapper "$thriveReal" "$thriveWrapper" --set DOTNET_ROOT "${dotnetRoot}"
        done
      ''
      + lib.optionalString stdenv.hostPlatform.isLinux ''
        exe="builds/Thrive.${stdenv.hostPlatform.linuxArch}"
        dataDir="$out/libexec/data_Thrive_linuxbsd_${stdenv.hostPlatform.linuxArch}"

        install -D --mode 755 --target-directory "$out/libexec" "$exe"
        # Godot names the resource pack after the project, not the architecture-suffixed executable.
        install -D --mode 644 --target-directory "$out/libexec" builds/Thrive.pck
        mkdir --parents "$dataDir"
        cp --archive builds/publish/* "$dataDir/"
        cp --archive --dereference "${godot}/libexec/GodotSharp/Api/Release/"* "$dataDir/"
        hostfxrPath="$(realpath "${dotnetRoot}"/host/fxr/*/libhostfxr${stdenv.hostPlatform.extensions.sharedLibrary})"
        # Keep the flat path Godot probes, but load the same canonical runtime
        # library first so hostfxr can infer dotnet_root from its real location.
        ln --symbolic "$hostfxrPath" "$dataDir/libhostfxr${stdenv.hostPlatform.extensions.sharedLibrary}"
        for file in builds/native/*; do
          install -D --mode 644 "$file" "$out/libexec/lib/$(basename "$file")"
          cp --archive --dereference "$file" "$dataDir/"
        done
        install -D --mode 644 assets/misc/icon.png "$out/share/icons/hicolor/256x256/apps/thrive.png"

        mkdir --parents "$out/bin"
        makeWrapper "$out/libexec/Thrive.${stdenv.hostPlatform.linuxArch}" "$out/bin/thrive" \
          --set DOTNET_ROOT "${dotnetRoot}" \
          --prefix LD_LIBRARY_PATH : "${lib.makeLibraryPath linuxRuntimeLibs}" \
          --prefix LD_PRELOAD : "$hostfxrPath" \
          --run "cd $out/libexec"
      ''
      + ''
        runHook postInstall
      '';

      passthru = {
        updateScript = nix-update-script { };
      };

      meta = {
        description = "Evolution simulation game about surviving as a microbe on an alien world";
        longDescription = ''
          Thrive is an open-source evolution simulation. The player starts as a microbe on an alien world and
          adapts to survive in a sandbox science setting. Gameplay includes cell stage mechanics, strategy
          elements, and scientific inspiration from biology. The source project uses the Godot engine with C#.
        '';
        homepage = "https://revolutionarygamesstudio.com/";
        changelog = "https://github.com/Revolutionary-Games/Thrive/releases/tag/v${finalAttrs.version}";
        license = lib.licenses.gpl3Plus;
        maintainers = with lib.maintainers; [
          gamedungeon
          philocalyst
        ];
        mainProgram = "thrive";
        platforms = with lib.platforms; darwin ++ linux;
      };
    })
)

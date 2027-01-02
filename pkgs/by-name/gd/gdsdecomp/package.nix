{
  stdenv,
  lib,
  buildPackages,
  fetchFromGitHub,
  nuget-to-json,
  writeShellScript,

  # nativeBuildInputs
  gettext,
  installShellFiles,
  perl,
  pkg-config,
  cargo,
  rustPlatform,
  rustc,
  scons,

  wayland-scanner,

  darwin,

  # buildInputs
  embree,
  enet,
  fontconfig,
  freetype,
  glslang,
  graphite2,
  libjpeg_turbo,
  libogg,
  libpng,
  libtheora,
  libvorbis,
  libwebp,
  makeWrapper,
  mbedtls,
  openxr-loader,
  pcre2,
  recastnavigation,
  sdl3,
  vulkan-loader,
  wslay,
  zlib,
  zstd,

  dotnetCorePackages,

  dbus,
  libdecor,
  libx11,
  libxcursor,
  libxext,
  libxfixes,
  libxi,
  libxinerama,
  libxkbcommon,
  libxrandr,
  libxrender,
  wayland,

  apple-sdk_26,
  harfbuzz,
  moltenvk,

  libGL,

  withPlatform ? if stdenv.hostPlatform.isDarwin then "macos" else "linuxbsd",
}:
let
  mkSconsFlagsFromAttrSet = lib.mapAttrsToList (
    k: v: if builtins.isString v then "${k}=${v}" else "${k}=${builtins.toJSON v}"
  );

  arch = stdenv.hostPlatform.linuxArch;

  harfbuzz-raster = harfbuzz.override {
    withRaster = true;
    withVector = true;
    withCairo = true;
  };

  harfbuzz-icu = harfbuzz-raster.override {
    withIcu = true;
    harfbuzz = harfbuzz-raster;
  };

  dotnet-sdk = dotnetCorePackages.sdk_10_0-source;

  nugetDeps = ./deps.json;

  attrs = rec {
    # pinned gdsdecomp godot engine fork
    src = fetchFromGitHub {
      owner = "nikitalita";
      repo = "godot";
      rev = "850c331d6f9f379c2c69a77f22701918271a6fe6";
      hash = "sha256-45uPdAFxlFEQB/dQ0URMzTsU1+dKn6EmNJHmrv9ic8k=";
    };

    godotVer = "4.8";

    pname = "gdsdecomp";
    version = "2.7.4";

    gdsSrc = fetchFromGitHub {
      owner = "GDRETools";
      repo = "gdsdecomp";
      tag = "v${version}";
      hash = "sha256-BQ05pI36utrdBOFerPTNTQIpqAqJ0y0ts34+z1bk+SY=";
    };

    cargoDeps = rustPlatform.fetchCargoVendor {
      src = "${gdsSrc}/external/vtracer";
      hash = "sha256-bKn+W/6hqD+5hI6fb1OIw84+TUEsnzX8R8HIoO/Ya0g=";
    };

    cargoRoot = "modules/gdsdecomp/external/vtracer";

    __structuredAttrs = true;

    binary = lib.concatStringsSep "." [
      "godot"
      withPlatform
      "editor"
      arch
    ];

    separateDebugInfo = true;

    env = {
      # Set the build name which is part of the version. In official downloads, this
      # is set to 'official'. When not specified explicitly, it is set to
      # 'custom_build'. Other platforms packaging Godot (Gentoo, Arch, Flatpack
      # etc.) usually set this to their name as well.
      #
      # See also 'methods.py' in the Godot repo and 'build' in
      # https://docs.godotengine.org/en/stable/classes/class_engine.html#class-engine-method-get-version-info
      BUILD_NAME = "nixpkgs";
    }
    // lib.optionalAttrs stdenv.hostPlatform.isDarwin {
      NIX_CFLAGS_COMPILE = toString [
        "-I${lib.getDev harfbuzz-icu}/include/harfbuzz"
        "-I${lib.getDev recastnavigation}/include/recastnavigation"
      ];
    };

    prePatch = ''
      cp -r --no-preserve=mode,ownership ${gdsSrc} modules/gdsdecomp
    '';

    patches = lib.optional (stdenv.hostPlatform.isDarwin) ./fix-moltenvk-detection.patch;

    postPatch = ''
      # gdsdecomp cli arguments patch
      patch -p1 main/main.cpp ${gdsSrc}/patches/main-cli-parse-inject.patch
      # this stops scons from hiding e.g. NIX_CFLAGS_COMPILE
      perl -pi -e '{ $r += s:(env = Environment\(.*):\1\nenv["ENV"] = os.environ: } END { exit ($r != 1) }' SConstruct
    ''
    + lib.optionalString (libGL != null) ''
      substituteInPlace thirdparty/glad/egl.c \
        --replace-fail \
          'static const char *NAMES[] = {"libEGL.so.1", "libEGL.so"}' \
          'static const char *NAMES[] = {"${lib.getLib libGL}/lib/libEGL.so"}'

      substituteInPlace thirdparty/glad/gl.c \
        --replace-fail \
          'static const char *NAMES[] = {"libGLESv2.so.2", "libGLESv2.so"}' \
          'static const char *NAMES[] = {"${lib.getLib libGL}/lib/libGLESv2.so"}' \

      substituteInPlace thirdparty/glad/gl{,x}.c \
        --replace-fail \
          '"libGL.so.1"' \
          '"${lib.getLib libGL}/lib/libGL.so"'
    ''
    + ''
      substituteInPlace thirdparty/volk/volk.c \
        --replace-fail \
          'dlopen("libvulkan.so.1"' \
          'dlopen("${lib.getLib vulkan-loader}/lib/libvulkan.so"'
    ''
    + lib.optionalString stdenv.hostPlatform.isDarwin (
      ''
        substituteInPlace platform/macos/export/export_plugin.cpp \
          --replace-fail \
            /usr/bin/codesign \
            '${lib.getExe' darwin.sigtool "sigtool"}'
      ''
      # https://github.com/godotengine/godot/issues/107199
      + ''
        substituteInPlace drivers/metal/SCsub \
          --replace-fail \
            'env_metal.Append(CCFLAGS=["-fmodules", "-fcxx-modules"])' \
            ""
      ''
    );

    preConfigure = ''
      # gdsdecomp dotnet deps
      dotnet restore modules/gdsdecomp/godot-mono-decomp/GodotMonoDecomp/GodotMonoDecomp.csproj
      dotnet restore modules/gdsdecomp/godot-mono-decomp/GodotMonoDecompNativeAOT/GodotMonoDecompNativeAOT.csproj
    '';

    preBuild = ''
      # setting gdre version
      echo '#define GDRE_VERSION "${version}"' > modules/gdsdecomp/utility/gdre_version.gen.h
      substituteInPlace modules/gdsdecomp/SCsub \
        --replace-fail \
          'write_version_header(os.path.join(MODULE_DIR, "utility", "gdre_version.gen.h"))' \
          ""
    ''
    +
      # darwin needs $HOME/.cache/clang/ModuleCache.
      lib.optionalString stdenv.hostPlatform.isDarwin ''
        export HOME=$(mktemp -d)
      '';

    sconsFlags = mkSconsFlagsFromAttrSet (
      {
        production = true; # Set defaults to build Godot for use in production
        target = "editor";
        platform = withPlatform;

        use_lto = true;
        ccflags = "-fno-strict-aliasing";
        # on darwin: ld: unknown option: --build-id
        linkflags = lib.optionalString (!stdenv.hostPlatform.isDarwin) "-Wl,--build-id";

        # template_release does not have path overrides
        disable_path_overrides = false;
        # disable gdsdecomp branch checker
        ignore_godot_branch_check = true;

        no_editor_splash = true;
        debug_symbols = true;
        module_text_server_fb_enabled = true;
        minizip = true;
        deprecated = true;
        fontconfig = true;
        module_gridmap_enabled = true;
        disable_3d = false;
        # keeping dbus for desktop portals
        dbus = true;

        # disable unneeded modules
        use_volk = false;
        accesskit = false;
        module_camera_enabled = false;
        module_mobile_vr_enabled = false;
        module_upnp_enabled = false;
        module_websocket_enabled = false;
        module_csg_enabled = true;
        alsa = false;
        pulseaudio = false;
        speechd = false;
        touch = false;
        udev = false;
        module_mono_enabled = false;

        # force libraries in nixpkgs
        builtin_glslang = false;
        builtin_graphite = false;
        builtin_sdl = false;

        # libraries that aren't available in nixpkgs
        builtin_msdfgen = true;
        builtin_rvo2_2d = true;
        builtin_rvo2_3d = true;
        builtin_xatlas = true;

        # using system clipper2 is currently not implemented
        builtin_clipper2 = true;

        use_sowrap = false;
        redirect_build_objects = false; # Avoid copying build objects to output
      }
      // lib.optionalAttrs stdenv.hostPlatform.isLinux {
        wayland = true;
        x11 = true;
      }
      // lib.optionalAttrs stdenv.hostPlatform.isDarwin { generate_bundle = "yes"; }
    );

    enableParallelBuilding = true;

    strictDeps = true;

    propagatedSandboxProfile = lib.optionalString stdenv.hostPlatform.isDarwin ''
      (allow file-read* (subpath "/System/Library/CoreServices/SystemAppearance.bundle"))
    '';

    depsBuildBuild = lib.optionals (stdenv.buildPlatform != stdenv.hostPlatform) [
      buildPackages.stdenv.cc
      pkg-config
    ];

    buildInputs = [
      embree
      enet
      fontconfig
      freetype
      glslang
      graphite2
      libjpeg_turbo
      libogg
      libpng
      libtheora
      libvorbis
      libwebp
      makeWrapper
      mbedtls
      openxr-loader
      pcre2
      recastnavigation
      sdl3
      vulkan-loader
      wslay
      zlib
      zstd
    ]
    ++ dotnet-sdk.packages
    ++ lib.optionals stdenv.hostPlatform.isLinux [
      dbus
      libdecor
      libx11
      libxcursor
      libxext
      libxfixes
      libxi
      libxinerama
      libxkbcommon
      libxrandr
      libxrender
      wayland
    ]
    ++ lib.optionals stdenv.hostPlatform.isDarwin [
      apple-sdk_26
      harfbuzz-icu
      moltenvk
    ];

    nativeBuildInputs = [
      cargo
      dotnet-sdk
      gettext
      installShellFiles
      perl
      pkg-config
      rustc
      scons
    ]
    ++ [ rustPlatform.cargoSetupHook ]
    ++ lib.optionals stdenv.hostPlatform.isLinux [ wayland-scanner ]
    ++ lib.optionals stdenv.hostPlatform.isDarwin [ darwin.sigtool ];

    postBuild = lib.optionalString stdenv.hostPlatform.isDarwin ''
      scons "''${sconsFlags[@]}" generate_bundle=yes
    '';

    installPhase = ''
      runHook preInstall

      mkdir -p "$out"/{bin,libexec,lib,share}
      cp -r bin/${binary} "$out"/libexec/
      cp -r bin/libGodotMonoDecompNativeAOT.so "$out"/lib/
      cp -r --no-preserve=mode,ownership "${gdsSrc}"/standalone "$out"/share/gdsdecomp

      "$out/libexec/${binary}" --headless --path "$out/share/gdsdecomp" --import

      cd "$out"/bin
      makeWrapper "$out/libexec/${binary}" "$out/bin/gdsdecomp" \
        --chdir "$out/share/gdsdecomp" \
        --prefix LD_LIBRARY_PATH : "$out/lib" \
        --prefix PATH : "${dotnet-sdk}/bin" \
        --set DOTNET_ROOT "${dotnet-sdk}/share/dotnet"

      cd -

      mkdir -p "$out"/share/{applications,icons/hicolor/scalable/apps}

      cp ${gdsSrc}/icons/RELogoBig.svg "$out/share/icons/hicolor/scalable/apps/gdsdecomp.svg"
      cp ${./icon.png} "$out/share/icons/gdsdecomp.png"

      install -Dm644 /dev/stdin "$out/share/applications/gdsdecomp.desktop" <<EOF
      [Desktop Entry]
      Name=Godot RE Tools
      Comment=Godot reverse engineering tools
      Keywords=game development;development;IDE;game engine;
      Exec=$out/bin/gdsdecomp
      Icon=gdsdecomp
      Terminal=false
      Type=Application
      Categories=Development;IDE;
      EOF
    ''
    + lib.optionalString stdenv.hostPlatform.isDarwin ''
      mkdir -p "$out"/Applications
      cp -r bin/godot_macos_editor.app "$out"/Applications/GodotMono.app
    '';

    requiredSystemFeatures = [
      # fixes: No space left on device
      "big-parallel"
    ];

    passthru.update-deps = writeShellScript "fetch-gdsdecomp-deps" ''
      set -euo pipefail
      export PATH="${
        lib.makeBinPath [
          dotnet-sdk
          nuget-to-json
        ]
      }:$PATH"

      tmp=$(mktemp -d)
      trap 'rm -rf "$tmp"' EXIT

      cp -r ${gdsSrc} "$tmp/gdsdecomp"
      chmod -R +w "$tmp/gdsdecomp"
      cd "$tmp/gdsdecomp"

      dotnet restore --packages "$tmp/nuget_pkgs" \
        godot-mono-decomp/GodotMonoDecomp/GodotMonoDecomp.csproj
      dotnet restore --packages "$tmp/nuget_pkgs" \
        godot-mono-decomp/GodotMonoDecompNativeAOT/GodotMonoDecompNativeAOT.csproj

      nuget-to-json "$tmp/nuget_pkgs"
    '';

    meta = {
      homepage = "https://github.com/GDRETools/gdsdecomp";
      description = "Godot reverse engineering tools";
      license = lib.licenses.mit;
      platforms = [
        "x86_64-linux"
        "aarch64-linux"
        "aarch64-darwin"
      ];
      maintainers = with lib.maintainers; [ jakka ];
      mainProgram = "gdsdecomp";
    };

  };
in
stdenv.mkDerivation (
  dotnetCorePackages.addNuGetDeps {
    inherit nugetDeps;
    overrideFetchAttrs = old: rec {
      runtimeIds = map (system: dotnetCorePackages.systemToDotnetRid system) old.meta.platforms;
      buildInputs =
        old.buildInputs
        ++ lib.concatLists (lib.attrValues (lib.getAttrs runtimeIds dotnet-sdk.targetPackages));
    };
  } attrs
)

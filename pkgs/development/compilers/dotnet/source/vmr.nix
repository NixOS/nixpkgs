{
  llvmPackages_20,
  lib,
  fetchFromGitHub,
  fetchurl,
  dotnetCorePackages,
  jq,
  curl,
  git,
  cmake,
  pkg-config,
  brotli,
  zlib,
  icu,
  lttng-ust_2_12,
  krb5,
  glibcLocales,
  ensureNewerSourcesForZipFilesHook,
  darwin,
  swift,
  xcbuild,
  openssl,
  getconf,
  python3,
  xmlstarlet,
  nodejs,
  cpio,
  ninja,
  callPackage,
  unzip,
  yq,
  installShellFiles,
  runCommand,
  pkgsBuildHost,
  sigtool,
  libunwind,
  rapidjson,
  zstd,

  baseName ? "dotnet",
  bootstrapSdk,
  releaseManifestFile,
  tarballHash,
  hasRuntime,
}:

let
  llvmPackages = llvmPackages_20;

  stdenv = llvmPackages.stdenv;

  inherit (stdenv)
    buildPlatform
    hostPlatform
    ;
  inherit (stdenv.hostPlatform) isLinux isDarwin;
  isCross = !lib.systems.equals stdenv.buildPlatform stdenv.hostPlatform;

  releaseManifest = lib.importJSON releaseManifestFile;
  inherit (releaseManifest) sourceRepository tag;
  release = releaseManifest.${if hasRuntime then "release" else "sdkVersion"};

  buildRid = dotnetCorePackages.systemToDotnetRid buildPlatform.system;
  hostRid = dotnetCorePackages.systemToDotnetRid hostPlatform.system;
  buildArch = lib.elemAt (lib.splitString "-" buildRid) 1;
  hostArch = lib.elemAt (lib.splitString "-" hostRid) 1;

  _icu = if isDarwin then darwin.ICU else icu;

  _libunwind =
    if isDarwin then
      libunwind
    else
      libunwind.overrideAttrs (
        old:
        if (lib.versionAtLeast old.version "1.10") then
          lib.warn "dotnet/source/vmr: using original libunwind. override can be removed" { }
        else
          rec {
            version = "1.10.0-rc2";

            src = fetchFromGitHub {
              owner = "libunwind";
              repo = "libunwind";
              tag = "v${version}";
              hash = "sha256-v1gWgy3IZfWGdhyOHKvSYlBrohN2DNtUgOJNVxdxOak=";
            };
          }
      );

  version = release;

  runtimeDeps =
    hostPlatform:
    [
      brotli
      zlib
      _icu
      openssl
    ]
    ++ lib.optionals hostPlatform.isLinux [
      krb5
      lttng-ust_2_12
    ]
    ++ lib.optionals hostPlatform.isDarwin [
      krb5
    ]
    ++ lib.optionals (lib.versionAtLeast version "10") [
      _libunwind
      rapidjson
    ]
    ++ lib.optionals (lib.versionAtLeast version "11") [
      zstd
    ];

in
stdenv.mkDerivation {
  pname = "${baseName}-vmr";
  inherit version;

  strictDeps = true;
  __structuredAttrs = true;

  # TODO: fix this in the binary sdk packages
  preHook = lib.optionalString stdenv.hostPlatform.isDarwin ''
    addToSearchPath DYLD_LIBRARY_PATH "${_icu}/lib"
    export DYLD_LIBRARY_PATH
  '';

  src = fetchurl {
    url = "${sourceRepository}/archive/refs/tags/${tag}.tar.gz";
    hash = tarballHash;
  };

  depsBuildBuild = lib.optionals isCross (
    [
      pkgsBuildHost.llvmPackages_20.stdenv.cc
    ]
    ++ runtimeDeps stdenv.buildPlatform
  );

  nativeBuildInputs = [
    # this gets copied into the tree, but we still need the sandbox profile
    bootstrapSdk
    # the propagated build inputs in llvm.dev break swift compilation
    llvmPackages.llvm.out
    ensureNewerSourcesForZipFilesHook
    jq
    curl.bin
    git
    cmake
    pkg-config
    python3
    xmlstarlet
    unzip
    yq
    installShellFiles
  ]
  ++ lib.optionals (lib.versionAtLeast version "9") [
    nodejs
  ]
  ++ lib.optionals (lib.versionAtLeast version "10") [
    cpio
  ]
  ++ lib.optionals (lib.versionAtLeast version "11") [
    ninja
  ]
  ++ lib.optionals isDarwin [
    getconf
    xcbuild
    swift
    sigtool
  ];

  buildInputs = runtimeDeps stdenv.hostPlatform;

  # This is required to fix the error:
  # > CSSM_ModuleLoad(): One or more parameters passed to a function were not valid.
  # The error occurs during
  # AppleCryptoNative_X509ImportCollection -> ReadX509 -> SecItemImport
  # while importing trustedroots/codesignctl.pem. This happens during any dotnet
  # restore operation.
  # Enabling com.apple.system.opendirectoryd.membership causes swiftc to use
  # /var/folders for its default cache path, so the swiftc -module-cache-path
  # patch below is required.
  sandboxProfile = ''
    (allow file-read* (subpath "/private/var/db/mds/system"))
    (allow mach-lookup (global-name "com.apple.SecurityServer")
                       (global-name "com.apple.system.opendirectoryd.membership"))
  '';

  patches =
    lib.optionals isCross (
      [ ./clr-cc-cross.patch ] ++ lib.optional (lib.versionAtLeast version "11") ./fix-cross-linker.patch
    )
    ++ lib.optionals (lib.versionAtLeast version "9" && lib.versionOlder version "10") [
      ./UpdateNuGetConfigPackageSourcesMappings-don-t-add-em.patch
      ./vmr-compiler-opt-v9.patch

      # fixes 'error : Object reference not set to an instance of an object.' when building MSBuildLocator.proj
      (fetchpatch2 {
        url = "https://github.com/NuGet/NuGet.Client/pull/7744.patch";
        stripLen = 1;
        extraPrefix = "src/nuget-client/";
        hash = "sha256-Sz+IqjiuwW2aYpukWavRWPX7Ejrgf5bWtkOA65YlOo8=";
      })
    ]
    ++ lib.optionals (lib.versionOlder version "9") [
      ./fix-aspnetcore-portable-build.patch
      ./vmr-compiler-opt-v8.patch
    ]
    # see passthru.hasCrossTargetBug
    ++ lib.optional (
      lib.versionAtLeast version "10" && lib.versionOlder version "11"
    ) ./Prefer-DOTNET_ROOT-over-directory-traversal-when-fin.patch
    ++ lib.optionals (lib.versionAtLeast version "11") (
      [
        ./Prefer-DOTNET_ROOT-over-directory-traversal-when-fin.2.patch
        # https://github.com/dotnet/runtime/issues/139522
        ./Fix-coreclrpal-link-order-in-mscordac.patch
      ]
      ++ lib.optional isDarwin ./fix-cmake-darwin.patch
    );

  postPatch = ''
    # set the sdk version in global.json to match the bootstrap sdk
    # we purposely rename global.json first, because it can break dotnet --version
    mv global.json{,~}
    sdk_version=$(${bootstrapSdk}/bin/dotnet --version)
    jq '.tools.dotnet=$dotnet | .sdk.version=$dotnet' global.json~ --arg dotnet "$sdk_version" > global.json

    patchShebangs $(find -name \*.sh -type f -executable)

    # I'm not sure why this is required, but these files seem to use the wrong
    # property name.
    # TODO: not needed in 9.0?
    [[ ! -f src/xliff-tasks/eng/Versions.props ]] || \
      sed -i 's:\bVersionBase\b:VersionPrefix:g' \
        src/xliff-tasks/eng/Versions.props

    # at least in 9.0 preview 1, this package depends on a specific beta build
    # of System.CommandLine
    xmlstarlet ed \
      --inplace \
      -s //Project -t elem -n PropertyGroup \
      -s \$prev -t elem -n NoWarn -v '$(NoWarn);NU1603' \
      src/nuget-client/src/NuGet.Core/NuGet.CommandLine.XPlat/NuGet.CommandLine.XPlat.csproj

    # AD0001 crashes intermittently in source-build-reference-packages with
    # CSC : error AD0001: Analyzer 'Microsoft.NetCore.CSharp.Analyzers.Runtime.CSharpDetectPreviewFeatureAnalyzer' threw an exception of type 'System.NullReferenceException' with message 'Object reference not set to an instance of an object.'.
    # https://github.com/dotnet/roslyn/issues/81645
    xmlstarlet ed \
      --inplace \
      -s //Project -t elem -n PropertyGroup \
      -s \$prev -t elem -n NoWarn -v '$(NoWarn);AD0001' \
      src/source-build-assets/src/referencePackages/Directory.Build.props

  ''
  + lib.optionalString (lib.versionOlder version "10") ''
    # https://github.com/microsoft/ApplicationInsights-dotnet/issues/2848
    xmlstarlet ed \
      --inplace \
      -u //_:Project/_:PropertyGroup/_:BuildNumber -v 0 \
      src/source-build-externals/src/application-insights/.props/_GlobalStaticVersion.props
  ''
  + lib.optionalString hasRuntime ''

    # this fixes compile errors with clang 15 (e.g. darwin)
    substituteInPlace \
      src/runtime/src/native/libs/CMakeLists.txt \
      --replace-fail 'add_compile_options(-Weverything)' 'add_compile_options(-Wall)'

    # fix missing target vendor
    substituteInPlace \
      src/runtime/src/coreclr/nativeaot/BuildIntegration/Microsoft.NETCore.Native.Unix.targets \
      --replace-fail '$(CrossCompileArch)-linux-' '$(CrossCompileArch)-unknown-linux-'
  ''
  # use brotli from nixpkgs instead of the bundled copy (see also buildFlags)
  + lib.optionalString hasRuntime (
    ''
      # make sure that the build cannot use the bundled copy
      rm -r src/runtime/src/native/external/brotli
    ''
    + lib.optionalString (lib.versionOlder version "9") ''
      substituteInPlace \
        src/runtime/eng/SourceBuild.props \
        --replace-fail \
        '/p:ArcadeBuildFromSource=true</InnerBuildArgs>' \
        '/p:ArcadeBuildFromSource=true --cmakeargs -DCLR_CMAKE_USE_SYSTEM_BROTLI=true</InnerBuildArgs>'
    ''
    + lib.optionalString (lib.versionAtLeast version "9" && lib.versionOlder version "10") ''
      substituteInPlace \
        src/runtime/eng/DotNetBuild.props \
        --replace-fail \
        "<InnerBuildArgs Condition=\"'\$(PortableBuild)' != 'true'\">\$(InnerBuildArgs) --cmakeargs -DCLR_CMAKE_USE_SYSTEM_BROTLI=true" \
        "<InnerBuildArgs>\$(InnerBuildArgs) --cmakeargs -DCLR_CMAKE_USE_SYSTEM_BROTLI=true"

      substituteInPlace \
        src/runtime/src/coreclr/nativeaot/BuildIntegration/Microsoft.NETCore.Native.Unix.targets \
        --replace-fail \
        "'\$(UseSystemBrotli)' != 'false' and Exists('\$(IlcSdkPath)nonportable.txt')" \
        "'\$(UseSystemBrotli)' != 'false'"
    ''
    + lib.optionalString (lib.versionAtLeast version "9") (
      let
        libs = [ brotli ] ++ lib.optional (lib.versionAtLeast version "11") zstd;
        args = lib.concatMapStringsSep "," (p: "-L${lib.getLib p}/lib;-Wl,-rpath,${lib.getLib p}/lib") libs;
      in
      ''
        # apps that publish with NativeAOT link brotli from nixpkgs
        substituteInPlace \
          src/runtime/src/coreclr/nativeaot/BuildIntegration/Microsoft.NETCore.Native.Unix.targets \
          --replace-fail \
          '<LinkerArg Include="-Wl,--as-needed"' \
          '<LinkerArg Include="${args}" />
          <LinkerArg Include="-Wl,--as-needed"'
      ''
    )
  )
  + lib.optionalString (lib.versionAtLeast version "9" && hasRuntime) (
    ''
      # repro.csproj fails to restore due to missing freebsd packages
      xmlstarlet ed \
        --inplace \
        -s //Project -t elem -n PropertyGroup \
        -s \$prev -t elem -n RuntimeIdentifiers -v ${hostRid} \
        src/runtime/src/coreclr/tools/aot/ILCompiler/repro/repro.csproj

      # https://github.com/dotnet/runtime/pull/98559#issuecomment-1965338627
      xmlstarlet ed \
        --inplace \
        -s //Project -t elem -n PropertyGroup \
        -s \$prev -t elem -n NoWarn -v '$(NoWarn);CS9216' \
        src/runtime/Directory.Build.props

      # https://github.com/dotnet/source-build/issues/3131#issuecomment-2030215805
      substituteInPlace \
        src/aspnetcore/eng/Dependencies.props \
        --replace-fail \
        "'\$(DotNetBuildSourceOnly)' == 'true'" \
        "'\$(DotNetBuildSourceOnly)' == 'true' and \$(PortableBuild) == 'false'"

      # https://github.com/dotnet/source-build/issues/4325
      xmlstarlet ed \
        --inplace \
        -r '//Target[@Name="UnpackTarballs"]/Move' -v Copy \
        eng/init-source-only.proj

      # error: _FORTIFY_SOURCE requires compiling with optimization (-O) [-Werror,-W#warnings]
      substituteInPlace \
        src/runtime/src/coreclr/ilasm/CMakeLists.txt \
        --replace-fail 'set_source_files_properties( prebuilt/asmparse.cpp PROPERTIES COMPILE_FLAGS "-O0" )' ""
    ''
    + lib.optionalString (lib.versionOlder version "10") ''

      # https://github.com/dotnet/source-build/issues/4444
      xmlstarlet ed \
        --inplace \
        -s '//Project/Target/MSBuild[@Targets="Restore"]' \
        -t attr -n Properties -v "NUGET_PACKAGES='\$(CurrentRepoSourceBuildPackageCache)'" \
        src/aspnetcore/eng/Tools.props
      # patch packages installed from npm cache
      xmlstarlet ed \
        --inplace \
        -s //Project -t elem -n Import \
        -i \$prev -t attr -n Project -v "${./patch-npm-packages.proj}" \
        src/aspnetcore/eng/DotNetBuild.props
    ''
  )
  + lib.optionalString (isLinux && hasRuntime) (
    ''
      substituteInPlace \
        src/runtime/src/native/libs/System.Security.Cryptography.Native/opensslshim.c \
        --replace-fail '"libssl.so"' '"${openssl.out}/lib/libssl.so"'

      substituteInPlace \
        src/runtime/src/native/libs/System.Net.Security.Native/pal_gssapi.c \
        --replace-fail '"libgssapi_krb5.so.2"' '"${lib.getLib krb5}/lib/libgssapi_krb5.so.2"'

      substituteInPlace \
        src/runtime/src/native/libs/System.Globalization.Native/pal_icushim.c \
        --replace-fail '"libicui18n.so"' '"${icu}/lib/libicui18n.so"' \
        --replace-fail '"libicuuc.so"' '"${icu}/lib/libicuuc.so"'
    ''
    + lib.optionalString (lib.versionAtLeast version "9") ''
      substituteInPlace \
        src/runtime/src/native/libs/System.Globalization.Native/pal_icushim.c \
        --replace-fail '#define VERSIONED_LIB_NAME_LEN 64' '#define VERSIONED_LIB_NAME_LEN 256'
    ''
    + lib.optionalString (lib.versionOlder version "9") ''
      substituteInPlace \
        src/runtime/src/native/libs/System.Globalization.Native/pal_icushim.c \
        --replace-warn 'libicuucName[64]' 'libicuucName[256]' \
        --replace-warn 'libicui18nName[64]' 'libicui18nName[256]'
    ''
  )
  + lib.optionalString (isDarwin && hasRuntime) (
    ''
      substituteInPlace \
        src/runtime/src/native/libs/System.Globalization.Native/CMakeLists.txt \
        --replace-fail '/usr/lib/libicucore.dylib' '${darwin.ICU}/lib/libicucore.dylib'

      substituteInPlace \
        src/runtime/src/installer/managed/Microsoft.NET.HostModel/HostModelUtils.cs \
    ''
    + lib.optionalString (lib.versionOlder version "10") "  src/sdk/src/Tasks/Microsoft.NET.Build.Tasks/targets/Microsoft.NET.Sdk.targets \\\n"
    + ''
        --replace-fail '/usr/bin/codesign' '${sigtool}/bin/codesign'

      # fix: strip: error: unknown argument '-n'
      substituteInPlace \
        src/runtime/eng/native/functions.cmake \
        --replace-fail ' -no_code_signature_warning' ""

      # [...]/installer.singlerid.targets(434,5): error MSB3073: The command "pkgbuild [...]" exited with code 127
      xmlstarlet ed \
        --inplace \
        -s //Project -t elem -n PropertyGroup \
        -s \$prev -t elem -n SkipInstallerBuild -v true \
        src/runtime/Directory.Build.props
    ''
    + lib.optionalString (lib.versionAtLeast version "10" && hasRuntime) ''
      xmlstarlet ed \
        --inplace \
        -s //Project -t elem -n PropertyGroup \
        -s \$prev -t elem -n SkipInstallerBuild -v true \
        src/aspnetcore/Directory.Build.props
    ''
    + ''
      # stop passing -sdk without a path
      # stop using xcrun
      # add -module-cache-path to fix swift errors, see sandboxProfile
      # <unknown>:0: error: unable to open output file '/var/folders/[...]/C/clang/ModuleCache/[...]/SwiftShims-[...].pcm': 'Operation not permitted'
      # <unknown>:0: error: could not build Objective-C module 'SwiftShims'
      substituteInPlace \
        src/runtime/src/native/libs/System.Security.Cryptography.Native.Apple/CMakeLists.txt \
        --replace-fail ' -sdk ''${CMAKE_OSX_SYSROOT}' "" \
        --replace-fail 'xcrun swiftc' 'swiftc -module-cache-path "$ENV{HOME}/.cache/module-cache"'

      # fix: strip: error: unknown argument '-n'
      substituteInPlace \
        src/runtime/src/coreclr/nativeaot/BuildIntegration/Microsoft.NETCore.Native.targets \
    ''
    + lib.optionalString (
      lib.versionAtLeast version "9" && hasRuntime
    ) "  src/runtime/src/native/managed/native-library.targets \\\n"
    + ''
        --replace-fail ' -no_code_signature_warning' ""

      # ld: library not found for -ld_classic
      substituteInPlace \
        src/runtime/src/coreclr/nativeaot/BuildIntegration/Microsoft.NETCore.Native.Unix.targets \
    ''
    + lib.optionalString (
      lib.versionOlder version "10" && hasRuntime
    ) "  src/runtime/src/coreclr/tools/aot/ILCompiler/ILCompiler.csproj \\\n"
    + "  --replace-fail 'Include=\"-ld_classic\"' \"\"\n"
    + lib.optionalString (lib.versionOlder version "9" && hasRuntime) ''
      # [...]/build.proj(123,5): error : Did not find PDBs for the following SDK files:
      # [...]/build.proj(123,5): error : sdk/8.0.102/System.Resources.Extensions.dll
      # [...]/build.proj(123,5): error : sdk/8.0.102/System.CodeDom.dll
      # [...]/build.proj(123,5): error : sdk/8.0.102/FSharp/System.Resources.Extensions.dll
      # [...]/build.proj(123,5): error : sdk/8.0.102/FSharp/System.CodeDom.dll
      substituteInPlace \
        build.proj \
        --replace-fail 'FailOnMissingPDBs="true"' 'FailOnMissingPDBs="false"'

      substituteInPlace \
        src/runtime/src/mono/CMakeLists.txt \
        --replace-fail '/usr/lib/libicucore.dylib' '${darwin.ICU}/lib/libicucore.dylib'
    ''
  )
  + lib.optionalString (isCross && lib.versionOlder version "10") ''
    # copy the patched script into runtime
    # v10+ does this itself in UpdateEngCommonFiles
    cp src/{arcade,runtime}/eng/common/native/init-compiler.sh
  '';

  prepFlags = [
    "--no-artifacts"
    "--no-prebuilts"
    "--with-packages"
    bootstrapSdk.artifacts
  ]
  # https://github.com/dotnet/source-build/issues/5286#issuecomment-3097872768
  ++ lib.optional (lib.versionAtLeast version "10") "-p:SkipArcadeSdkImport=true";

  configurePhase =
    let
      prepScript = if (lib.versionAtLeast version "9") then "./prep-source-build.sh" else "./prep.sh";
    in
    ''
      runHook preConfigure
      # The build process tries to overwrite some things in the sdk (e.g.
      # SourceBuild.MSBuildSdkResolver.dll), so it needs to be mutable.
      mkdir .dotnet
      cp -r ${bootstrapSdk}/share/dotnet/* .dotnet/
      chmod -R +w .dotnet
    ''
    + lib.optionalString (lib.versionAtLeast version "10") ''
      dotnet nuget add source "${bootstrapSdk.artifacts}"
    ''
    + ''
      ${prepScript} "''${prepFlags[@]}"
    ''
    + lib.optionalString (!hasRuntime) ''
      mkdir .shared-components
      cp -r "${bootstrapSdk.artifacts}"/* .shared-components/
      chmod +w -R .shared-components/
      # zip dependencies unzipped in bootstrap installPhase, so they can be found
      find .shared-components/assets . -name \*.tar -exec gzip -f --fast {} \;
      buildFlags+=(--with-shared-components "$PWD"/.shared-components)
    ''
    + ''

      runHook postConfigure
    '';

  postConfigure = lib.optionalString (lib.versionAtLeast version "9" && hasRuntime) ''
    # see patch-npm-packages.proj
    typeset -f isScript patchShebangs > src/aspnetcore/patch-shebangs.sh
  '';

  dontConfigureNuget = true; # NUGET_PACKAGES breaks the build
  dontUseCmakeConfigure = true;

  env = {
    # https://github.com/NixOS/nixpkgs/issues/38991
    # bash: warning: setlocale: LC_ALL: cannot change locale (en_US.UTF-8)
    LOCALE_ARCHIVE = lib.optionalString (
      isLinux && glibcLocales != null
    ) "${glibcLocales}/lib/locale/locale-archive";

    # clang: error: argument unused during compilation:
    # '-Wa,--compress-debug-sections' [-Werror,-Wunused-command-line-argument]
    # caused by separateDebugInfo
    NIX_CFLAGS_COMPILE = "-Wno-unused-command-line-argument";
  }
  // lib.optionalAttrs (stdenv.hostPlatform.isDarwin && lib.versionAtLeast version "11") {
    # error : supplying the --target arm64-apple-macos14.0 != arm64-apple-darwin argument to a nix-wrapped compiler may not work correctly
    NIX_CC_WRAPPER_SUPPRESS_TARGET_WARNING = "1";
  }
  // lib.optionalAttrs isCross {
    TOOLCHAIN = stdenv.hostPlatform.config;
    ROOTFS_DIR = runCommand "rootfs" { } ''
      mkdir $out
      ln -s /nix $out/
    '';
  };

  buildFlags = [
    "--with-packages"
    bootstrapSdk.artifacts
    "--clean-while-building"
    "--release-manifest"
    releaseManifestFile
  ]
  ++ lib.optionals (lib.versionAtLeast version "9") [
    "--source-build"
  ]
  ++ lib.optionals (lib.versionAtLeast version "10" && hasRuntime) [
    "--with-system-libs"
    "all"
  ]
  # https://github.com/dotnet/source-build/issues/5521
  ++ lib.optionals (version == "11.0.0-preview.2") [
    "--branding"
    "repodefault "
  ]
  ++ lib.optionals (isCross && lib.versionAtLeast version "10") [
    "--arch"
    hostArch
  ]
  ++ [
    "--" # msbuild args follow here
    "-p:PortableBuild=true"
  ]
  ++ lib.optional (hostRid != buildRid) "-p:TargetRid=${hostRid}"
  ++ lib.optional (isCross && !lib.versionAtLeast version "10") "-p:TargetArchitecture=${hostArch}";

  buildPhase = ''
    runHook preBuild

    # on darwin, in a sandbox, this causes:
    # CSSM_ModuleLoad(): One or more parameters passed to a function were not valid.
    export DOTNET_GENERATE_ASPNET_CERTIFICATE=0

    # CLR_CC/CXX need to be set to stop the build system from using clang-11,
    # which is unwrapped
    version= \
    CLR_CC=$(command -v $CC) \
    CLR_CXX=$(command -v $CXX) \
  ''
  + lib.optionalString isCross ''
    CLR_CC_FOR_${buildArch}=$(command -v $CC_FOR_BUILD) \
    CLR_CXX_FOR_${buildArch}=$(command -v $CXX_FOR_BUILD) \
  ''
  + ''
      ./build.sh "''${buildFlags[@]}"

    runHook postBuild
  '';

  outputs = [
    "out"
    "man"
  ];

  installPhase =
    let
      assets = if (lib.versionAtLeast version "9") then "assets" else hostArch;
      # 10.0.0-preview.6 ends up creating duplicate files in .nupkgs, for example in
      # Microsoft.Internal.Runtime.AspNetCore.Transport.10.0.0-preview.6.25358.103.nupkg
      #
      # lib/net10.0//System.Diagnostics.EventLog.pdb
      # lib/net10.0/System.Diagnostics.EventLog.pdb
      unzipFlags = "-q" + lib.optionalString (lib.versionAtLeast version "10") "o" + "d";
    in
    ''
      runHook preInstall

      mkdir -p "$out"/lib

      pushd "artifacts/${assets}/Release"
      find . -name \*.tar.gz | while read archive; do
        target=$out/lib/$(basename "$archive" .tar.gz)
        # dotnet 9 currently has two copies of the sdk tarball
        [[ ! -e "$target" ]] || continue
        mkdir "$target"
        tar -C "$target" -xzf "$PWD/$archive"
      done
      popd

    ''
    # unzip tarballs so we don't break dependency detection
    + lib.optionalString (lib.versionAtLeast version "10") ''
      find "$out"/lib/Private.SourceBuilt.Artifacts.*.${hostRid}/assets . -name \*.gz -exec gunzip {} \;
    ''
    + ''
      local -r unpacked="$PWD/.unpacked"
      for nupkg in $out/lib/Private.SourceBuilt.Artifacts.*.${hostRid}/{,SourceBuildReferencePackages/}*.nupkg; do
          rm -rf "$unpacked"
          unzip ${unzipFlags} "$unpacked" "$nupkg"
          chmod -R +rw "$unpacked"
          rm "$nupkg"
          mv "$unpacked" "$nupkg"
          # TODO: should we fix executable flags here? see dotnetInstallHook
      done

      installManPage src/sdk/documentation/manpages/sdk/*

      runHook postInstall
    '';

  ${if stdenv.hostPlatform.isDarwin && lib.versionAtLeast version "10" then "postInstall" else null} =
    ''
      mkdir -p "$out"/nix-support
      echo ${sigtool} > "$out"/nix-support/manual-sdk-deps
    '';

  # stripping dlls results in:
  # Failed to load System.Private.CoreLib.dll (error code 0x8007000B)
  # stripped crossgen2 results in:
  # Failure processing application bundle; possible file corruption.
  # this needs to be a bash array
  preFixup = ''
    stripExclude=(\*.dll crossgen2)
  '';

  separateDebugInfo = true;

  passthru = {
    inherit releaseManifest buildRid hostRid;
    icu = _icu;
    # ilcompiler is currently broken: https://github.com/dotnet/source-build/issues/1215
    hasILCompiler = lib.versionAtLeast version "9";
    hasCrossTargetBug = false;
  };

  meta = {
    description = "Core functionality needed to create .NET Core projects, that is shared between Visual Studio and CLI";
    homepage = "https://dotnet.github.io/";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [ corngood ];
    mainProgram = "dotnet";
    platforms = [
      "x86_64-linux"
      "aarch64-linux"
      "aarch64-darwin"
    ];
  };
}

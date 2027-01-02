{
  lib,
  callPackage,
  coreutils,
  stdenv,
  fetchFromGitHub,
  fetchSwiftPMDeps,
  gnutar,
  makeWrapper,
  swift,
  swiftpm,
  pkg-config,
  libimobiledevice,
  libimobiledevice-glue,
  libplist,
  libusbmuxd,
  linkFarm,
  llvmPackages,
  open-apple-macros,
  openssl,
  unzip,
  versionCheckHook,
  xz,
  xtoolBuildHook,
  zip,
  zlib,
}:

let
  # same layout as the darwin-tools-linux-llvm release
  toolset = linkFarm "xtool-toolset" {
    "bin/ld64.lld" = lib.getExe' llvmPackages.lld "ld64.lld";
    "bin/libtool" = lib.getExe' llvmPackages.llvm "llvm-libtool-darwin";
    "bin/dsymutil" = lib.getExe' llvmPackages.llvm "dsymutil";
  };

  # same layout as the OpenAppleMacros release
  openAppleMacros = linkFarm "xtool-open-apple-macros" {
    "info.json" = "${open-apple-macros}/share/open-apple-macros/info.json";
    OpenAppleMacrosServer = "${open-apple-macros}/libexec/swift/plugins/OpenAppleMacrosServer";
  };
in
stdenv.mkDerivation (finalAttrs: {
  pname = "xtool";
  version = "1.27.0";

  __structuredAttrs = true;
  strictDeps = true;

  src = fetchFromGitHub {
    owner = "xtool-org";
    repo = "xtool";
    tag = finalAttrs.version;
    hash = "sha256-4jiNluljk6u5649jeTQ9Nu4ll9Q3uEgBo3qv/BSfrro=";
  };

  patches = [ ./sdk-version-overrides.patch ];

  swiftpmDeps = fetchSwiftPMDeps {
    inherit (finalAttrs) pname version src;
    hash = "sha256-yIjOcydSu+iAvGVBGZVTukR2jLhBVb+KDpcUrA0teew=";
  };

  nativeBuildInputs = [
    makeWrapper
    pkg-config
    swift
    swiftpm
  ];

  buildInputs = [
    libimobiledevice
    libimobiledevice-glue
    libplist
    libusbmuxd
    openssl
    xz
    zlib
  ];

  env = {
    XTOOL_VERSION = finalAttrs.version;
    # use the nixpkgs libraries instead of downloading prebuilt xcframeworks
    XTL_SYSTEM_LIBRARIES = "1";
  };

  doCheck = true;

  makeWrapperArgs = [
    # commands xtool runs from PATH
    "--suffix"
    "PATH"
    ":"
    (lib.makeBinPath [
      coreutils
      gnutar
      unzip
      zip
    ])
  ]
  # build the Darwin SDK with nixpkgs' tools instead of downloaded binaries
  # Xcode provides the SDK on macOS
  ++ lib.optionals stdenv.hostPlatform.isLinux [
    "--set-default"
    "XTL_TOOLSET_TARBALL"
    toolset
    "--set-default"
    "XTL_OAM_TARBALL"
    openAppleMacros
  ];

  postInstall = ''
    wrapProgram "$out/bin/xtool" "''${makeWrapperArgs[@]}"
  '';

  nativeInstallCheckInputs = [ versionCheckHook ];
  doInstallCheck = true;

  passthru = {
    sdk = callPackage ./sdk.nix { xtool = finalAttrs.finalPackage; };

    tests =
      let
        # builds one of upstream's examples the way their Examples/test.sh does
        buildExample =
          name: dir: extraAttrs:
          stdenv.mkDerivation (
            {
              name = "xtool-${name}";
              inherit (finalAttrs) src;
              sourceRoot = "${finalAttrs.src.name}/Examples/${dir}";

              nativeBuildInputs = [
                (xtoolBuildHook.override { xtool = finalAttrs.finalPackage; })
                swiftpm
              ];

              xtoolBuildFlags = [
                "--triple"
                "arm64-apple-ios-simulator"
              ];
            }
            // extraAttrs
          );
      in
      {
        demo-simple = buildExample "demo-simple" "DemoSimple" { };

        demo-tca = buildExample "demo-tca" "DemoTCA" {
          swiftpmDeps = fetchSwiftPMDeps {
            name = "xtool-demo-tca";
            inherit (finalAttrs) src;
            sourceRoot = "${finalAttrs.src.name}/Examples/DemoTCA";
            hash = "sha256-q86v9UoEqD5afZN9tS/zfgjheS1t0/p5GhZradwcKMk=";
          };
        };
      };
  };

  meta = {
    description = "Cross-platform Xcode replacement";
    homepage = "https://xtool.sh";
    changelog = "https://github.com/xtool-org/xtool/releases/tag/${finalAttrs.version}";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [
      anish
      liu-bits
    ];
    mainProgram = "xtool";
    platforms = [
      "x86_64-linux"
      "aarch64-linux"
    ]
    ++ lib.platforms.darwin;
  };
})

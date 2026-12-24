{
  lib,
  stdenv,
  applyPatches,
  fetchFromGitHub,
  fetchpatch2,
  cmake,
  ninja,
  pkg-config,
  makeBinaryWrapper,
  avcpp,
  boost,
  concurrentqueue,
  dav1d,
  ffmpeg,
  fmt,
  freetype,
  glm,
  harfbuzz,
  libass,
  libGL,
  libogg,
  libopus,
  libvorbis,
  libwebp,
  openal,
  pugixml,
  readerwriterqueue,
  sdl3,
  toml11,
  unordered_dense,
  utf8cpp,
  vulkan-headers,
  vulkan-loader,
  zlib,
  nix-update-script,
}:

let
  dataDir =
    if stdenv.hostPlatform.isDarwin then
      "Applications/Impacto.app/Contents/Resources"
    else
      "share/impacto";
  program =
    if stdenv.hostPlatform.isDarwin then
      "Applications/Impacto.app/Contents/MacOS/Impacto"
    else
      "share/impacto/impacto";

  # Where impacto keeps its config and logs (SDL_GetPrefPath)
  userDataDir =
    if stdenv.hostPlatform.isDarwin then
      ''os.getenv("HOME") .. "/Library/Application Support"''
    else
      ''(os.getenv("XDG_DATA_HOME") or (os.getenv("HOME") .. "/.local/share"))'';
in
stdenv.mkDerivation (finalAttrs: {
  pname = "impacto";
  version = "1.0.0";

  __structuredAttrs = true;
  strictDeps = true;

  src = fetchFromGitHub {
    owner = "CommitteeOfZero";
    repo = "impacto";
    tag = finalAttrs.version;
    hash = "sha256-2I8Jv4HY8Cv+k3Q++I8XSpMi5MFj1/F5Qjk3qQFmI+0=";
  };

  patches = [
    # Use nixpkgs' libraries instead of the ones vcpkg provides, and don't
    # copy them into the package
    ./use-nixpkgs-dependencies.patch
    # Create ~/.config/Committee of Zero/Impacto on first start
    # https://github.com/CommitteeOfZero/impacto/pull/637, remove with the next release
    (fetchpatch2 {
      url = "https://github.com/CommitteeOfZero/impacto/commit/89e4cd37a61a8017c088cb5b641d8304b7ff98a6.patch?full_index=1";
      hash = "sha256-j1iC5nem/H3NLqDdgvZnUDIL8+LftXAb80+lTywcoao=";
    })
    # Show the app icon on darwin
    # https://github.com/CommitteeOfZero/impacto/pull/639, remove once merged and released
    ./macos-bundle-icon.patch
    # OpenAL Soft defines these extension macros as empty before 1.25
    # Remove once openal-soft >= 1.25 reaches master
    ./openal-soft-1.24.patch
  ];

  nativeBuildInputs = [
    cmake
    ninja
    pkg-config
    makeBinaryWrapper
  ];

  buildInputs = [
    avcpp
    boost
    concurrentqueue
    dav1d
    ffmpeg
    fmt
    freetype
    glm
    harfbuzz
    libass
    libGL
    libogg
    libopus
    libvorbis
    libwebp
    openal
    pugixml
    readerwriterqueue
    sdl3
    toml11
    unordered_dense
    utf8cpp
    vulkan-headers
    vulkan-loader
    zlib
  ];

  cmakeFlags = [
    (lib.cmakeFeature "CMAKE_INSTALL_PREFIX" "${placeholder "out"}/share/impacto")
    (lib.cmakeFeature "FETCHCONTENT_SOURCE_DIR_LIBATRAC9" "${finalAttrs.passthru.sources.libatrac9}")
    (lib.cmakeFeature "FETCHCONTENT_SOURCE_DIR_MAGIC_ENUM" "${finalAttrs.passthru.sources.magic-enum}")
    (lib.cmakeFeature "FETCHCONTENT_SOURCE_DIR_IMGUI" "${finalAttrs.passthru.sources.imgui}")
    (lib.cmakeBool "FETCHCONTENT_FULLY_DISCONNECTED" true)
    # impacto turns this off for itself, but not for its vendored libraries;
    # the scanner can't find the C++ headers on darwin
    (lib.cmakeBool "CMAKE_CXX_SCAN_FOR_MODULES" false)
  ]
  ++ lib.optionals stdenv.hostPlatform.isDarwin [
    # libatrac9 is installed in the bundle's Frameworks, which is on the rpath
    (lib.cmakeFeature "CMAKE_INSTALL_NAME_DIR" "@rpath")
  ];

  postInstall =
    lib.optionalString stdenv.hostPlatform.isDarwin ''
      # impacto looks for its data in the bundle's Resources on darwin
      mkdir -p $out/Applications
      mv $out/share/impacto/Impacto.app $out/Applications/
      mv $out/share/impacto/{profiles,gamedefinitions.lua} $out/Applications/Impacto.app/Contents/Resources/
      rm -r $out/share
    ''
    + ''
      # Keep impacto's own files in the store, and game data, patches and saves
      # next to its config and logs in the user's data directory
      cat > $out/${dataDir}/basepaths.lua <<EOF
      local dataDir = ${userDataDir} .. "/Committee of Zero/Impacto"
      root.BasePaths = {
        RootInstallDir = "$out/${dataDir}",
        RootGamedataDir = dataDir .. "/gamedata",
        RootProfilesDir = "$out/${dataDir}/profiles",
        RootPatchesDir = dataDir .. "/patches",
        RootSavesDir = dataDir .. "/saves",
      };
      EOF

      makeWrapper $out/${program} $out/bin/impacto
    '';

  # The program lives next to its data files in share/impacto
  stripDebugList = [ "share/impacto" ];

  passthru = {
    # Pinned in impacto's CMakeLists.txt; check them when updating
    sources = {
      # FetchContent skips PATCH_COMMAND when the source is given
      libatrac9 = applyPatches {
        name = "libatrac9-source";
        src = fetchFromGitHub {
          owner = "Thealexbarney";
          repo = "LibAtrac9";
          rev = "efca2e3af35562a09a9bb6deed90e45b4b824dc4";
          hash = "sha256-V919MhVCPG11k1qGJWKp52HZEkbYU/+Ca4qF18ougiA=";
        };
        postPatch = ''
          cp ${finalAttrs.src}/vendor/patches/LibAtrac9/CMakeLists.txt .

          # Copy the header now, since the source is read-only during the build
          install -Dm644 C/src/libatrac9.h include/libatrac9/libatrac9.h
          substituteInPlace CMakeLists.txt \
            --replace-fail "file(COPY C/src/libatrac9.h DESTINATION \''${CMAKE_CURRENT_SOURCE_DIR}/include/libatrac9)" ""
        '';
      };
      magic-enum = fetchFromGitHub {
        owner = "Neargye";
        repo = "magic_enum";
        rev = "591b64351ea8442f8b8fa044ff335d6943e8e6e0";
        hash = "sha256-oEFNs3IiqjkR5BfwEgfybcTbBxo7YbbQCwIfkeP6AF8=";
      };
      imgui = fetchFromGitHub {
        owner = "ocornut";
        repo = "imgui";
        tag = "v1.92.9b-docking";
        hash = "sha256-PknWLxYuXQ73TCFN+eKOJDNLGbg/ZqKSF6mFxkJG6vI=";
      };
    };

    updateScript = nix-update-script {
      # Skip the nightly 1.0.0-dev.N tags
      extraArgs = [ "--version-regex=^([0-9.]+)$" ];
    };
  };

  meta = {
    description = "Reimplementation of the MAGES. visual novel engine";
    homepage = "https://github.com/CommitteeOfZero/impacto";
    changelog = "https://github.com/CommitteeOfZero/impacto/releases/tag/${finalAttrs.src.tag}";
    license = with lib.licenses; [
      isc
      mit # LibAtrac9, magic_enum, imgui
    ];
    maintainers = with lib.maintainers; [ iedame ];
    mainProgram = "impacto";
    platforms = lib.platforms.linux ++ lib.platforms.darwin;
  };
})

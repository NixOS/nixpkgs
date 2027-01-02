{
  lib,
  stdenv,
  fetchFromGitHub,
  fetchurl,
  rustPlatform,
  rustc,
  cargo,
  pkg-config,
  cargo-about,
  removeReferencesTo,
  wayland,
  aws-lc,
  vulkan-loader,
  libGL,
  libxkbcommon,
  libx11,
  libxcb,
  libxfixes,
  libxi,
  fontconfig,
  dbus,
}:

let
  sources = lib.importJSON ./sources.json;

  unpackArchives =
    lockFile: directory: archives:
    ''
      mkdir -p ${directory}
      # Upstream's build downloads the archives again unless their directory
      # contains a copy of the lock file.
      cp ${lockFile} ${directory}
    ''
    + lib.concatMapStrings (archive: ''
      tar -xf ${fetchurl archive} -C ${directory} --strip-components=1
    '') archives;

  dlopenLibraries = [
    dbus
    fontconfig
    libGL
    libx11
    libxcb
    libxfixes
    libxi
    libxkbcommon
    vulkan-loader
    wayland
  ];
in
stdenv.mkDerivation (finalAttrs: {
  pname = "graphite";
  version = "0.9.0";

  src = fetchFromGitHub {
    owner = "GraphiteEditor";
    repo = "Graphite";
    tag = "v${finalAttrs.version}";
    hash = "sha256-8ev4Or7af/5iQvqa+b1NSxf8XKo+th3lCywFSHzJ2wI=";
  };

  cargoDeps = rustPlatform.fetchCargoVendor {
    inherit (finalAttrs) pname version src;
    hash = "sha256-BCQO6X/gq5b33S4/WTJ7Him99BRPGvx9iZQ06rWtc1Q=";
  };

  nativeBuildInputs = [
    rustPlatform.cargoSetupHook
    rustc
    cargo
    pkg-config
    cargo-about
    removeReferencesTo
  ];

  buildInputs = [ aws-lc ];

  postPatch = ''
    # Upstream sets the version only in its release workflow
    substituteInPlace Cargo.toml \
      --replace-fail 'version = "0.0.0"' 'version = "${finalAttrs.version}"'

    ${unpackArchives ".branding" "branding" sources.branding}
    ${unpackArchives "desktop/ui-egui/.assets" "desktop/ui-egui/assets" sources.uiAssets}

    # fetchCargoVendor keeps only the crate's own directory, but fastnoise-lite
    # build script needs this file from elsewhere in the repository.
    # https://github.com/Keavon/FastNoiseLite/blob/26c1ac62e124d68ff970c2423dcda2ef24344060/Rust/build.rs#L1-L12
    cp ${finalAttrs.cargoDeps.vendorStaging}/git/*/WGSL/FastNoiseLite.wgsl $cargoDepsCopy/*/fastnoise-lite-*/
  '';

  env.GRAPHITE_GIT_COMMIT_HASH = sources.rev;

  buildPhase = ''
    runHook preBuild
    cargo run build desktop
    runHook postBuild
  '';

  installPhase = ''
    runHook preInstall

    app_id=art.graphite.Graphite

    install -Dm755 target/release/graphite -t $out/bin

    install -Dm644 desktop/assets/$app_id.desktop -t $out/share/applications
    install -Dm644 desktop/assets/$app_id.xml -t $out/share/mime/packages

    install -Dm644 branding/app-icons/graphite-linux.svg $out/share/icons/hicolor/scalable/apps/$app_id.svg
    install -Dm644 branding/file-icons/graphite-document.svg $out/share/icons/hicolor/scalable/mimetypes/$app_id.document.svg

    runHook postInstall
  '';

  postFixup = ''
    patchelf --add-rpath "${lib.makeLibraryPath dlopenLibraries}" $out/bin/graphite
    remove-references-to -t ${rustc} $out/bin/graphite
  '';

  disallowedReferences = [ rustc ];

  passthru.updateScript = ./update.nu;

  meta = {
    description = "Open source vector graphics editor and procedural design engine";
    homepage = "https://graphite.art";
    changelog = "https://github.com/GraphiteEditor/Graphite/releases/tag/v${finalAttrs.version}";
    mainProgram = "graphite";
    longDescription = ''
      Graphite is an open source vector graphics editor and procedural design engine.
      Create and animate with a nondestructive editing workflow that
      combines layer-based compositing with node-based generative design.
    '';

    # All Graphite code is dual-licensed under the MIT and Apache 2.0 licenses.
    # This derivation also bundles the official branding assets
    # which are licensed under the separate Graphite Branding License.
    license =
      with lib.licenses;
      AND [
        (OR [
          mit
          asl20
        ])
        (mkLicense {
          shortName = "graphite";
          fullName = "Graphite Branding License";
          url = "https://graphite.art/license/#branding";
          free = false;
          redistributable = true;
        })
      ];
    platforms = lib.platforms.linux;
    maintainers = with lib.maintainers; [ timon ];
  };
})

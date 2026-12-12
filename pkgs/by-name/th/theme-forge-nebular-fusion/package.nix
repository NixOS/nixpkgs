{
  lib,
  stdenv,
  rustPlatform,
  fetchFromGitHub,
  fetchNpmDeps,
  npmHooks,
  nodejs_22,
  cargo-tauri,
  pkg-config,
  python3,
  runCommand,
  writeText,
  nix-update-script,
  makeBinaryWrapper,
  wrapGAppsHook3,
  glib-networking,
  webkitgtk_4_1,
  gtk3,
  libsoup_3,
  openssl,
  theme-forge-stellar-burst,
  theme-forge-stellar-loom,
  theme-forge-solar-sail,
}:

let
  nodejs = nodejs_22;

  targets = {
    aarch64-darwin = "aarch64-apple-darwin";
    aarch64-linux = "aarch64-unknown-linux-gnu";
    x86_64-linux = "x86_64-unknown-linux-gnu";
  };

  # node_modules trees for the two lockfiles that are not the app's own.
  lockedNodeModules =
    {
      name,
      src,
      hash,
    }:
    stdenv.mkDerivation {
      inherit name src;
      npmDeps = fetchNpmDeps {
        name = "${name}-npm-deps";
        inherit src hash;
      };
      nativeBuildInputs = [
        nodejs
        npmHooks.npmConfigHook
      ];
      npmFlags = [ "--ignore-scripts" ];
      dontBuild = true;
      dontFixup = true;
      installPhase = ''
        runHook preInstall
        mkdir -p $out
        cp -RL node_modules $out/
        # Upstream stages these trees only without .bin and .cache entries.
        find $out \( -name .bin -o -name .cache \) -prune -exec rm -rf {} +
        runHook postInstall
      '';
    };

  rasterModules = lockedNodeModules {
    name = "tfsb-raster-resvg-modules";
    src = "${theme-forge-stellar-burst.src}/packages/tfsb-raster-resvg";
    hash = "sha256-4u+Pc4VYI9beKR06AEiGzUxmQNnQSKXc2CKTjJDtmyY=";
  };

  # Upstream's official Node.js 22.23.4 executable identities, per target.
  officialNode = {
    aarch64-darwin = {
      sha256 = "2cc28a1880d0774616959f2210ee739bffa6ac695c887e8988a496a21271f6c0";
      size = "113_002_944";
    };
    aarch64-linux = {
      sha256 = "7e48183361053f039294fbbc3ba586722fe756bf296d6cb8195356d10819cd16";
      size = "122_293_360";
    };
    x86_64-linux = {
      sha256 = "94efd062ed066c1a0b332e18249859c905e920eeada5df55d24c99b919629a90";
      size = "124_902_584";
    };
  };
  hostOfficialNode = officialNode.${stdenv.hostPlatform.system};

  systemLibraries = writeText "theme-forge-nebular-fusion-system-libraries" (
    lib.concatMapStringsSep "\n" toString (
      lib.optionals stdenv.hostPlatform.isLinux [
        gtk3
        webkitgtk_4_1
        libsoup_3
        openssl
      ]
    )
    + "\n"
  );
in
rustPlatform.buildRustPackage (finalAttrs: {
  pname = "theme-forge-nebular-fusion";
  version = "0.8.0";

  __structuredAttrs = true;

  src = fetchFromGitHub {
    owner = "Knowledge-Forge-AI";
    repo = "theme-forge-nebular-fusion";
    tag = "v${finalAttrs.version}";
    hash = "sha256-3a4640Fx79hW0/g0w32r4fYaDu4F3d7yNcaLCgZhD00=";
  };

  cargoRoot = "src-tauri";
  buildAndTestSubdir = "src-tauri";
  cargoHash = "sha256-TWVm8my5T1HE95BQLEU8Oqa7ip05cBkEGVXS5bRFJ4Q=";

  npmDeps = fetchNpmDeps {
    name = "${finalAttrs.pname}-${finalAttrs.version}-npm-deps";
    inherit (finalAttrs) src;
    hash = "sha256-Hat8HV3fxTp+9HhLMFTtZj8OWxWctDR1ap9ERttEvPw=";
  };
  npmFlags = [ "--ignore-scripts" ];

  previewModules = lockedNodeModules {
    name = "${finalAttrs.pname}-preview-modules";
    src = "${finalAttrs.src}/loom-preview-source";
    hash = "sha256-rD0xteNJ7GR+RdqAUUr1u//eCxGo/jMgNX6XREN7RQo=";
  };

  # Upstream pins the official Node.js 22.23.4 release as the embedded sidecar
  # runtime. In a nix-source build the runtime is nixpkgs' Node.js instead.
  #
  # authenticated-inputs/ holds upstream's packed component tarballs and
  # build-only tooling archives; the components come from nixpkgs instead.
  postPatch = ''
    rm -r authenticated-inputs
    nodeBinary=$(readlink -f ${lib.getExe nodejs})
    substituteInPlace tools/node-runtime-authority.mjs \
      --replace-fail 'version: "22.23.4",' 'version: "${nodejs.version}",' \
      --replace-fail 'v8: "12.4.254.21-node.57",' "v8: \"$(${lib.getExe nodejs} -p process.versions.v8)\"," \
      --replace-fail 'executableSha256: "${hostOfficialNode.sha256}",' "executableSha256: \"$(sha256sum "$nodeBinary" | cut -d' ' -f1)\"," \
      --replace-fail 'executableSize: ${hostOfficialNode.size},' "executableSize: $(wc -c < "$nodeBinary"),"
  '';

  nativeBuildInputs = [
    cargo-tauri.hook
    nodejs
    npmHooks.npmConfigHook
    pkg-config
    python3
  ]
  ++ lib.optionals stdenv.hostPlatform.isLinux [ wrapGAppsHook3 ]
  ++ lib.optionals stdenv.hostPlatform.isDarwin [ makeBinaryWrapper ];

  buildInputs = lib.optionals stdenv.hostPlatform.isLinux [
    glib-networking
    gtk3
    libsoup_3
    openssl
    webkitgtk_4_1
  ];

  env = {
    NEBULAR_BUILD_MODE = "nix-source";
    nebularTarget = targets.${stdenv.hostPlatform.system};
    nebularNode = lib.getExe nodejs;
    nebularNpm = "${nodejs}/lib/node_modules/npm/bin/npm-cli.js";
    nebularRustc = lib.getExe' rustPlatform.rust.rustc "rustc";
    nebularCargo = lib.getExe' rustPlatform.rust.cargo "cargo";
    nebularPkgConfig = lib.getExe' pkg-config "pkg-config";
    nebularSystemLibraries = "${systemLibraries}";
    nebularComponent_burst_out = "${theme-forge-stellar-burst}";
    nebularComponent_burst_src = "${theme-forge-stellar-burst.src}";
    nebularComponent_loom_out = "${theme-forge-stellar-loom}";
    nebularComponent_loom_src = "${theme-forge-stellar-loom.src}";
    nebularComponent_solar_out = "${theme-forge-solar-sail}";
    nebularComponent_solar_src = "${theme-forge-solar-sail.src}";
  };

  tauriBuildFlags = [
    "--config"
    # Run upstream's source frontend entry point from the app root; Tauri would
    # otherwise pick the prepared src-tauri/loom-payload package as the frontend.
    (builtins.toJSON {
      build.beforeBuildCommand = ''cd "$nebularStudioRoot" && node tools/source-frontend-build.mjs'';
    })
  ];

  preBuild = ''
    export nebularStudioRoot="$PWD"
    inputs="$NIX_BUILD_TOP/nebular-inputs"
    mkdir -p "$inputs"

    # Clean source projection: no generated, private or dependency trees.
    export nebularSourceRoot="$inputs/source"
    mkdir "$nebularSourceRoot"
    tar -C "$NIX_BUILD_TOP/$sourceRoot" \
      --exclude=./.git --exclude=./node_modules \
      --exclude=./target --exclude=./dist --exclude=./src-tauri/target \
      --exclude=./src-tauri/solar-sail-payload \
      -cf - . | tar -C "$nebularSourceRoot" -xf -
    chmod -R a-w "$nebularSourceRoot"

    # Component output roots, composed from the nixpkgs packages.
    nm=lib/node_modules/@knowledge-forge-ai
    burstRoot="$inputs/burst"
    cp -RL ${theme-forge-stellar-burst}/$nm/theme-forge-stellar-burst "$burstRoot"
    chmod -R u+w "$burstRoot"
    for f in native/directory-snapshot/src/directory_snapshot.c tools/build-directory-snapshot-native.mjs; do
      install -Dm644 "$nebularComponent_burst_src/$f" "$burstRoot/$f"
    done
    mkdir -p "$burstRoot/packages"
    cp -R "$nebularComponent_burst_src/packages/tfsb-raster-resvg" "$burstRoot/packages/"
    chmod -R u+w "$burstRoot/packages"
    cp -R ${rasterModules}/node_modules "$burstRoot/packages/tfsb-raster-resvg/node_modules"
    export nebularComponent_burst_root="$burstRoot"
    cp -RL ${theme-forge-stellar-loom}/$nm/theme-forge-stellar-loom "$inputs/loom"
    export nebularComponent_loom_root="$inputs/loom"
    cp -RL ${theme-forge-solar-sail}/$nm/theme-forge-solar-sail "$inputs/solar"
    export nebularComponent_solar_root="$inputs/solar"
    chmod -R a-w "$inputs/burst" "$inputs/loom" "$inputs/solar"

    # Upstream copies these trees with their modes; Astro and Vite write caches into them.
    cp -R ${finalAttrs.previewModules}/node_modules "$inputs/preview-modules"
    chmod -R u+w "$inputs/preview-modules"
    export nebularPreviewModules="$inputs/preview-modules"
    cp -RL node_modules "$inputs/frontend-modules"
    export nebularFrontendModules="$inputs/frontend-modules"
    export nebularCompiler="$(type -P "$CC")"
    export nebularLinker="$(type -P ld)"

    node ${./observations.mjs} "$inputs/observations.json"
    node tools/create-build-inputs.mjs "$inputs/observations.json" "$inputs/build-inputs.json"
    export NEBULAR_BUILD_INPUTS="$inputs/build-inputs.json"

    node --input-type=module -e '
      const { prepareAppResources } = await import(process.cwd() + "/tools/prepare-app-resources.mjs");
      const result = await prepareAppResources({ studioRoot: process.cwd(), buildInputs: process.env.NEBULAR_BUILD_INPUTS });
      console.log(JSON.stringify({ status: result.status, buildInputs: result.buildInputs }));
    '
    node tools/sidecar-verify.mjs --mode nix-source --build-inputs "$NEBULAR_BUILD_INPUTS"
  '';

  # The app authenticates the sidecar runtime (a copy of Node.js) and every
  # payload file by the SHA-256 recorded at build time; fixup must not touch them.
  dontStrip = true;
  dontPatchELF = true;
  dontPatchShebangs = true;
  # Only the GUI executable is wrapped; the sidecar is spawned with a cleared
  # environment from the GUI executable's directory.
  dontWrapGApps = true;

  # The Rust tests need prepared resources and a display.
  doCheck = false;

  postInstall =
    if stdenv.hostPlatform.isDarwin then
      ''
        makeWrapper "$out/Applications/Theme Forge Nebular Fusion.app/Contents/MacOS/theme-forge-nebular-fusion" "$out/bin/tfnf"
      ''
    else
      ''
        # The app resolves its resources at <prefix>/lib/theme-forge-nebular-fusion.
        if [ ! -d "$out/lib/theme-forge-nebular-fusion" ]; then
          mv "$out/lib/Theme Forge Nebular Fusion" "$out/lib/theme-forge-nebular-fusion"
        fi
        test -x "$out/bin/tfsb-studio-service"
      '';

  postFixup = lib.optionalString stdenv.hostPlatform.isLinux ''
    wrapGApp "$out/bin/theme-forge-nebular-fusion"
    ln -s theme-forge-nebular-fusion "$out/bin/tfnf"
  '';

  passthru = {
    updateScript = nix-update-script { };
    tests.smoke =
      let
        app = finalAttrs.finalPackage;
        paths =
          if stdenv.hostPlatform.isDarwin then
            {
              service = "${app}/Applications/Theme Forge Nebular Fusion.app/Contents/MacOS/tfsb-studio-service";
              payload = "${app}/Applications/Theme Forge Nebular Fusion.app/Contents/Resources/sidecar-payload";
            }
          else
            {
              service = "${app}/bin/tfsb-studio-service";
              payload = "${app}/lib/theme-forge-nebular-fusion/sidecar-payload";
            };
      in
      runCommand "${finalAttrs.pname}-smoke-test" { } ''
        ${lib.getExe python3} ${./smoke-test.py} "${paths.service}" "${paths.payload}"
        touch "$out"
      '';
  };

  meta = {
    description = "Desktop workbench for reviewing Theme Forge candidate evidence";
    homepage = "https://github.com/Knowledge-Forge-AI/theme-forge-nebular-fusion";
    changelog = "https://github.com/Knowledge-Forge-AI/theme-forge-nebular-fusion/releases/tag/v${finalAttrs.version}";
    license = lib.licenses.agpl3Plus;
    maintainers = with lib.maintainers; [ lair001 ];
    mainProgram = "tfnf";
    platforms = builtins.attrNames targets;
  };
})

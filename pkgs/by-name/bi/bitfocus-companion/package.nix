{
  stdenv,
  lib,
  fetchFromGitHub,
  fetchurl,
  nodejs_26,
  git,
  python3,
  udev,
  yarn-berry_4,
  libusb1,
  electron,
  makeWrapper,
  nix-update-script,

  moduleLibraries ? [ ],
}:

let
  yarn-berry = yarn-berry_4;

  builtinSurfaces = lib.mapAttrs (
    _: surface:
    fetchurl {
      url = surface.tarUrl;
      sha256 = surface.tarSha;
    }
  ) (lib.importJSON ./builtin-surface-modules.json);

  defaultLibs = [
    udev
    libusb1
  ];

  selectSystem =
    attrs:
    attrs.${stdenv.hostPlatform.system} or (throw "Unsupported system: ${stdenv.hostPlatform.system}");
  platform = selectSystem {
    x86_64-linux = "linux-x64";
    aarch64-linux = "linux-arm64";
    armv7l-linux = "linux-armv7l";
  };
in

stdenv.mkDerivation rec {
  pname = "bitfocus-companion";
  version = "5.1.4";

  __structuredAttrs = true;
  strictDeps = true;

  src = fetchFromGitHub {
    owner = "bitfocus";
    repo = "companion";
    tag = "v${version}";
    hash = "sha256-MOlSAO5A38UXSr9ZIUEBPhaZOBCGgs1PlAvi5S95eSs=";
  };

  passthru.updateScript = ./update.sh;

  postPatch = ''
    # patch out git calls to generate version strings.
    substituteInPlace tools/lib.mts --replace-fail "return await fcn()" "return \"${version}\" as unknown as T"

    # remove yarn config options which require network access at install time
    printf "nodeLinker: node-modules\nenableScripts: false\n" > .yarnrc.yml

    # remove node download, since we'll use the nix version
    substituteInPlace tools/build/package.mts \
      --replace-fail "const nodeVersions = await fetchNodejs(platformInfo)" "const nodeVersions: [string, string][] = []" \
      --replace-fail "await fs.createSymlink(latestRuntimeDir, path.join(runtimesDir, 'main'), 'dir')" ""

    substituteInPlace companion/lib/Instance/NodePath.ts \
      --replace-fail "if (!(await fs.pathExists(nodePath))) return null" "return '${lib.getExe nodejs_26}'"

    # allow all surface modules (builtin and user-downloaded) to find libudev, by adding
    # LD_LIBRARY_PATH to the env whitelist companion uses when spawning module child processes
    substituteInPlace companion/lib/Instance/Environment.ts \
      --replace-fail "'DISABLE_IPV6'," "'DISABLE_IPV6', 'LD_LIBRARY_PATH',"
  '';

  nativeBuildInputs = [
    nodejs_26
    yarn-berry.yarnBerryConfigHook
    git
    python3
    yarn-berry
    makeWrapper
  ];

  buildInputs = [
    nodejs_26
    electron
  ];

  missingHashes = ./missing-hashes.json;

  offlineCache = yarn-berry.fetchYarnBerryDeps {
    inherit src missingHashes;
    hash = "sha256-XqplNcR/if+lsAJai9AGTMfcrvxH5AAAsAwbQP/Hqa8=";
  };

  env = {
    ELECTRON_SKIP_BINARY_DOWNLOAD = 1;
    SKIP_LAUNCH_CHECK = true;
    ELECTRON = 0;
  };

  # with dontConfigure it doesn't seem to retrieve node_modules, so empty configurePhase instead
  configurePhase = ''
    runHook preConfigure
    runHook postConfigure
  '';

  buildPhase = ''
    runHook preBuild

    # tools/build/package.mts runs a second `yarn install` in dist/ for the native
    # dependencies; resolve it from the offline cache set up by yarnBerryConfigHook
    export YARN_ENABLE_NETWORK=0
    export YARN_CACHE_FOLDER="$PWD/.yarn/cache"

    # pre-populate builtin surface module cache to avoid network access during build
    ${lib.concatMapAttrsStringSep "\n" (name: surface: ''
      mkdir -p .cache/builtin-surfaces/${lib.escapeShellArg name}
      tar -xzf ${surface} --strip-components=1 -C .cache/builtin-surfaces/${lib.escapeShellArg name}
    '') builtinSurfaces}
    sha256sum assets/builtin-surface-modules.json | awk '{print $1}' > .cache/builtin-surfaces-checksum.txt

    yarn dist ${platform}

    runHook postBuild
  '';

  preInstall = ''
    # remove node runtime, since we will always use the nix node runtime
    rm -rf .cache/node-runtimes
    rm -rf dist/node-runtimes
  '';

  installPhase = ''
    runHook preInstall

    mkdir -p $out/share/bitfocus-companion
    cp -r * $out/share/bitfocus-companion/

    makeWrapper ${lib.getExe nodejs_26} $out/bin/bitfocus-companion \
      --add-flags $out/share/bitfocus-companion/dist/main.js \
      --prefix LD_LIBRARY_PATH : "${lib.makeLibraryPath (moduleLibraries ++ defaultLibs)}" \
      --set NODE_PATH $out/share/bitfocus-companion/node_modules

    runHook postInstall
  '';

  meta = {
    description = "Program for controlling Stream Deck devices";
    longDescription = "Bitfocus Companion enables the Elgato Stream Deck and other controllers to be a professional shotbox surface for an increasing amount of different presentation switchers, video playback software and broadcast equipment.";
    homepage = "https://bitfocus.io/companion";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [ tiebe ];
    mainProgram = "bitfocus-companion";
    platforms = lib.platforms.linux;
  };
}

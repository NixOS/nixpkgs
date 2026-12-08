{
  lib,
  stdenv,
  fetchFromGitHub,
  fetchzip,
  fetchNpmDeps,
  makeDesktopItem,
  copyDesktopItems,
  npm-lockfile-fix,
  makeWrapper,
  nodejs,
  electron_45,
}:
let
  dist =
    rec {
      x86_64-linux = {
        hashSrc = "sha256-2QeAv8tE1vcLpYhdxlnqa+LOe7ni9XBVrOLNcd98Ycc=";
        hashCache = "sha256-cR4BwSYl8D+gH26LxzC8ciegwb0daOFRnbBOue1qvnw=";
      };
      aarch64-linux = x86_64-linux;
      aarch64-darwin = {
        hash = "sha256-sg+Om63W9j/R/i7bph/972JbuhHV2ytm+ZTBgj0/OKM=";
      };
    }
    ."${stdenv.hostPlatform.system}"
      or (throw "drawio: No source for system: ${stdenv.hostPlatform.system}");
in
stdenv.mkDerivation (finalAttrs: {
  pname = "drawio";
  version = "33.0.6";

  src =
    if !stdenv.hostPlatform.isDarwin then
      fetchFromGitHub {
        owner = "jgraph";
        repo = "drawio-desktop";
        rev = "v${finalAttrs.version}";
        fetchSubmodules = true;
        hash = dist.hashSrc;
      }
    else
      fetchzip {
        url = "https://github.com/jgraph/drawio-desktop/releases/download/v${finalAttrs.version}/draw.io-arm64-${finalAttrs.version}.zip";
        inherit (dist) hash;
        stripRoot = false;
      };

  offlineCache = lib.optionalString (!stdenv.hostPlatform.isDarwin) (fetchNpmDeps {
    src = finalAttrs.src;
    hash = dist.hashCache;
  });

  nativeBuildInputs = [
    makeWrapper
  ]
  ++ lib.optionals (!stdenv.hostPlatform.isDarwin) [
    npm-lockfile-fix
    nodejs
    copyDesktopItems
  ];

  env.ELECTRON_SKIP_BINARY_DOWNLOAD = true;

  configurePhase = lib.optionalString (!stdenv.hostPlatform.isDarwin) ''
    runHook preConfigure

    export HOME="$TMPDIR"
    npm config set cache "$offlineCache"
    npm-lockfile-fix package-lock.json
    npm ci --offline --ignore-scripts --no-audit --no-fund
    patchShebangs node_modules/

    runHook postConfigure
  '';

  buildPhase = lib.optionalString (!stdenv.hostPlatform.isDarwin) ''
    runHook preBuild

    electron_dist="$(mktemp -d)"
    cp -r ${electron_45.dist}/. "$electron_dist"
    chmod -R u+w "$electron_dist"

    npm exec electron-builder -- \
      --dir \
      --config electron-builder-linux-mac.json \
      -c.electronDist="$electron_dist" \
      -c.electronVersion=${electron_45.version}

    runHook postBuild
  '';

  installPhase = ''
    runHook preInstall

  ''
  + lib.optionalString stdenv.hostPlatform.isDarwin ''
    mkdir -p $out/{Applications,bin}
    mv ./draw.io.app $out/Applications

    # Symlinking `draw.io` doesn't work; seems to look for files in the wrong place.
    makeWrapper $out/Applications/draw.io.app/Contents/MacOS/draw.io $out/bin/drawio
  ''
  + lib.optionalString (!stdenv.hostPlatform.isDarwin) ''
    mkdir -p "$out/share/lib/drawio"
    cp -r dist/*-unpacked/{locales,resources{,.pak}} "$out/share/lib/drawio"

    install -Dm644 build/icon.svg "$out/share/icons/hicolor/scalable/apps/drawio.svg"

    makeWrapper '${electron_45}/bin/electron' "$out/bin/drawio" \
      --add-flags "$out/share/lib/drawio/resources/app.asar" \
      --add-flags "\''${NIXOS_OZONE_WL:+\''${WAYLAND_DISPLAY:+--ozone-platform-hint=auto --enable-features=WaylandWindowDecorations --enable-wayland-ime=true}}" \
      --inherit-argv0
  ''
  + ''

    runHook postInstall
  '';

  desktopItems = [
    (makeDesktopItem {
      name = "drawio";
      exec = "drawio %U";
      icon = "drawio";
      desktopName = "drawio";
      comment = "draw.io desktop";
      mimeTypes = [
        "application/vnd.jgraph.mxfile"
        "application/vnd.visio"
      ];
      categories = [ "Graphics" ];
      startupWMClass = "draw.io";
    })
  ];

  meta = {
    description = "Desktop version of draw.io for creating diagrams";
    homepage = "https://about.draw.io/";
    license = lib.licenses.gpl3Only;
    changelog = "https://github.com/jgraph/drawio-desktop/releases/tag/v${finalAttrs.version}";
    maintainers = with lib.maintainers; [ darkonion0 ];
    platforms = lib.platforms.darwin ++ lib.platforms.linux;
    mainProgram = "drawio";
  };
})

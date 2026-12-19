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
  electron_44,
  nix-update-script,
}:
let
  dist =
    {
      x86_64-linux = {
        hashSrc = "sha256-TRrttSRlVo0behg49KLBYP9axfOxS1K695jdcc9KDXY=";
        hashCache = "sha256-obm+/CPkBaNO/zIfo+wboGXXvAjTQL4Wxg/Blo2V5Dg=";
      };
      aarch64-darwin = {
        hash = "sha256-2+XN3tC13GTwIy+AgaQ3nPYfzKj5916IcDkaQufSsSc=";
      };
    }
    ."${stdenv.hostPlatform.system}"
      or (throw "drawio: No source for system: ${stdenv.hostPlatform.system}");
in
stdenv.mkDerivation (finalAttrs: {
  pname = "drawio";
  version = "32.8.0";

  src =
    if stdenv.hostPlatform.isLinux then
      fetchFromGitHub {
        owner = "jgraph";
        repo = "drawio-desktop";
        rev = "v${finalAttrs.version}";
        fetchSubmodules = true;
        hash = dist.hashSrc;
      }
    else
      fetchzip {
        url = "https://github.com/jgraph/drawio-desktop/releases/download/v${finalAttrs.version}/draw.io-arm64-${finalAttrs.version}.dmg";
        inherit (dist) hash;
        stripRoot = false;
      };

  offlineCache = lib.optionalString (!stdenv.hostPlatform.isDarwin) (fetchNpmDeps {
    src = finalAttrs.src;
    hash = dist.hashCache;
  });

  nativeBuildInputs = lib.optionals (!stdenv.hostPlatform.isDarwin) [
    npm-lockfile-fix
    makeWrapper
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
    cp -r ${electron_44.dist}/. "$electron_dist"
    chmod -R u+w "$electron_dist"

    npm exec electron-builder -- \
      --dir \
      --config electron-builder-linux-mac.json \
      -c.electronDist="$electron_dist" \
      -c.electronVersion=${electron_44.version}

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

    makeWrapper '${electron_44}/bin/electron' "$out/bin/drawio" \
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

  passthru.updateScript = nix-update-script { };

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

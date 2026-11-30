{
  lib,
  stdenv,
  fetchFromGitHub,
  fetchYarnDeps,
  electron,
  yarn,
  nodejs,
  fixup-yarn-lock,
  writableTmpDirAsHomeHook,
  python3,
  makeWrapper,
  copyDesktopItems,
  makeDesktopItem,
  perl,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "parula";
  version = "0.9.43";

  __structuredAttrs = true;
  strictDeps = true;

  src = fetchFromGitHub {
    owner = "parula-app";
    repo = "parula";
    tag = "v${finalAttrs.version}";
    hash = "sha256-micw+SBcR52IH0BxAAG+hvMm8A0zBiN+lHMUZk0eVkU=";
  };

  yarnOfflineCache = fetchYarnDeps {
    yarnLock = ./yarn.lock;
    hash = "sha256-S3C73Q4oMwYajif3rRdF6gbB8EkG882UsoTfdgwz1zM=";
  };

  nativeBuildInputs = [
    yarn
    nodejs
    fixup-yarn-lock
    writableTmpDirAsHomeHook
    python3
    makeWrapper
    copyDesktopItems
    perl
  ];

  postPatch = ''
    (cd app/build && sh parula-brand.sh)

    cp ${./yarn.lock} "$PWD/yarn.lock"
    chmod u+rw "$PWD/yarn.lock"
    fixup-yarn-lock "$PWD/yarn.lock"

    for d in app desktop desktop/backend lib; do
      ln -sf "$PWD/yarn.lock" "$d/yarn.lock"
    done
  '';

  buildPhase = ''
    runHook preBuild

    yarn config set yarn-offline-mirror "$yarnOfflineCache"

    for d in app desktop desktop/backend lib; do
      (cd "$d" && yarn install --offline --frozen-lockfile --ignore-engines --ignore-scripts)
      patchShebangs "$d/node_modules"
    done

    # V2 versions are deprecated and renamed to original methods in electron45
    substituteInPlace desktop/node_modules/better-sqlite3/src/util/macros.cpp \
      --replace-fail 'HolderV2()' 'Holder()' \
      --replace-fail 'GetPrototypeV2()' 'GetPrototype()'

    pushd desktop

    export npm_config_nodedir="${electron.headers}"
    npx electron-rebuild \
      --version "${electron.version}" \
      --build-from-source \
      --force

    # electron-vite peaks at ~4.5 GB of ram, increase node's default 4 GB heap limit to prevent OOM.
    export NODE_OPTIONS="--max-old-space-size=8192"
    npx electron-vite build

    npx electron-builder \
      --linux dir \
      -c.asar=true \
      -c.npmRebuild=false \
      -c.electronDist="${electron.dist}" \
      -c.electronVersion="${electron.version}"

    popd

    runHook postBuild
  '';

  installPhase = ''
    runHook preInstall

    mkdir -p $out/share/parula
    cp -a desktop/dist/linux*-unpacked/resources/ $out/share/parula/

    makeWrapper "${lib.getExe electron}" "$out/bin/parula" \
      --inherit-argv0 \
      --set ELECTRON_FORCE_IS_PACKAGED 1 \
      --add-flags "$out/share/parula/resources/app.asar" \
      --add-flags "\''${NIXOS_OZONE_WL:+\''${WAYLAND_DISPLAY:+--ozone-platform-hint=auto --enable-features=WaylandWindowDecorations --enable-wayland-ime=true}}"

    # Backward compatibility symlink for mustang
    ln -s parula "$out/bin/mustang"

    install -Dm644 desktop/build/icon.png "$out/share/icons/hicolor/512x512/apps/parula.png"
    install -Dm644 app/frontend/asset/icon/general/logo-parula.svg "$out/share/icons/hicolor/scalable/apps/parula.svg"

    runHook postInstall
  '';

  desktopItems = [
    (makeDesktopItem {
      name = "parula";
      desktopName = "Parula";
      exec = "parula %U";
      type = "Application";
      icon = "parula";
      startupWMClass = "Parula";
      comment = "Full-featured desktop email, chat, video conference, calendar and contacts client";
      categories = [ "Network" ];
      mimeTypes = [
        "message/rfc822"
        "x-scheme-handler/mailto"
      ];
      terminal = false;
    })
  ];

  passthru.updateScript = ./update.sh;

  meta = {
    description = "Full-featured desktop email, chat, video conference, calendar and contacts client";
    downloadPage = "https://github.com/parula-app/parula";
    homepage = "https://parula.app";
    license = lib.licenses.eupl12;
    mainProgram = "parula";
    inherit (electron.meta) platforms;
    teams = with lib.teams; [ ngi ];
    # Parula upstream supports Darwin, but packaging needs to be implemented in a followup PR
    broken = stdenv.hostPlatform.isDarwin;
  };
})

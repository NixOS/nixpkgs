# Arduino App Lab (desktop, Wails app) for boards such as the Ventuno Q.
{
  lib,
  stdenv,
  stdenvNoCC,
  fetchFromGitHub,
  fetchurl,
  buildGoModule,
  wails,
  nodejs_22,
  nodejs_24,
  yarn-berry_4,
  pkg-config,
  gtk3,
  webkitgtk_4_1,
  autoPatchelfHook,
  wrapGAppsHook3,
  basedpyright,
  typescript-language-server,
  vscode-langservers-extracted,
  ruff,
  android-tools,
}:
let
  pname = "arduino-app-lab";
  version = "0.12.0";

  src = fetchFromGitHub {
    owner = "arduino";
    repo = "arduino-app-lab";
    tag = version;
    hash = "sha256-R5NBAmhtCv9djPbmyP7yHNyeRo42NJrpYtZKpDXZqcE=";
  };

  # FOD with network access: the frontend imports sibling monorepo
  # workspaces not declared in its own package.json, so the whole
  # workspace list is focused here, not just app-lab-desktop.
  # web-board-communication is excluded as unneeded by app-lab-desktop.
  #
  # Snapshots the finished node_modules, not just the yarn cache: a
  # cache-only rebuild offline still hits the network for some packages
  # despite the lockfile.
  #
  # Symlinks are kept as-is: .bin/* shims are relative symlinks that
  # break if their target is copied instead of linked.
  frontendNodeModules = stdenvNoCC.mkDerivation {
    pname = "${pname}-frontend-node-modules";
    inherit version src;

    nativeBuildInputs = [ nodejs_22 ];

    # Workspace symlinks are dangling in isolation here; valid once
    # copied into the main build, which has the same layout.
    dontCheckForBrokenSymlinks = true;

    # A FOD can't reference other store paths, which patchShebangs adds.
    dontPatchShebangs = true;

    buildPhase = ''
      runHook preBuild
      export HOME=$TMPDIR
      touch .env # avoids plugin-env-npm.js failing on missing NPM_TOKEN
      node .yarn/releases/yarn-4.18.0.cjs workspaces focus \
        '@bcmi-labs/app-lab-desktop' cloud-editor-mono \
        '@bcmi-labs/auth' \
        '@bcmi-labs/cloud-editor-board-communication-tools' \
        '@bcmi-labs/cloud-sidebar' \
        '@bcmi-labs/cloud-editor-common' \
        '@bcmi-labs/cloud-editor-core-ui' \
        '@bcmi-labs/cloud-editor-create-agent-client-ts' \
        '@bcmi-labs/cloud-editor-domain' \
        '@bcmi-labs/cloud-editor-infrastructure' \
        '@bcmi-labs/cloud-editor-dev-config' \
        '@bcmi-labs/al-license' \
        '@bcmi-labs/arduino-sass' \
        '@bcmi-labs/cloud-editor-images' \
        '@bcmi-labs/app-lab-ai-assistant' \
        '@bcmi-labs/cloud-editor-ui-components'
      runHook postBuild
    '';

    installPhase = ''
      runHook preInstall
      mkdir -p $out
      cp -r node_modules $out/node_modules
      runHook postInstall
    '';

    outputHashMode = "recursive";
    outputHash = "sha256-0AcFD69B7/lTfiblQIFmn+gv/C0TO/kd90fe1se22O4=";
  };

  # Board tools embedded via go:embed in internal/board/, replacing
  # download_resources.sh (needs network at build time).

  # Centralized: reused both in the URLs below and in postPatch's
  # extracted filenames, so a version bump can't drift between the two.
  serialDiscoveryVersion = "1.5.2";
  mdnsDiscoveryVersion = "1.1.0";
  arduinoFlasherCliVersion = "0.5.5-rc.1";
  arduinoLanguageServerVersion = "0.8.0-rc.1";
  arduinoCliLspVersion = "1.5.2-rc.1";
  clangdVersion = "22.1.8-2-rc2";
  notoEmojiVersion = "2.051";

  serialDiscovery = fetchurl {
    url = "https://downloads.arduino.cc/discovery/serial-discovery/serial-discovery_v${serialDiscoveryVersion}_Linux_64bit.tar.gz";
    hash = "sha256-epXXOGxmwIRv5KqWtgHnJ4OuZPVB6y9e20/J5poEttM=";
  };

  mdnsDiscovery = fetchurl {
    url = "https://downloads.arduino.cc/discovery/mdns-discovery/mdns-discovery_v${mdnsDiscoveryVersion}_Linux_64bit.tar.gz";
    hash = "sha256-aWb0BuW26A2Co4hwbW2dimPUYDXRnR5rT7Hr6vf+oFY=";
  };

  # Patched before embedding: once embedded it's just bytes, unreachable
  # by autoPatchelfHook's normal $out scan.
  arduinoFlasherCli = fetchurl {
    url = "https://github.com/arduino/arduino-flasher-cli/releases/download/v${arduinoFlasherCliVersion}/arduino-flasher-cli-${arduinoFlasherCliVersion}-linux-amd64.tar.gz";
    hash = "sha256-d9t+lR239VqkM9Ni92kOSbddaRnJFZsFE+FaeUCW6ns=";
  };

  # LSP backends for the AI assistant, go:embed'd from
  # internal/lsp/artifacts/. Upstream pins versions in
  # internal/lsp/scripts/versions.json.
  #
  # basedpyright/typescript-language-server/vscode-langservers-extracted/
  # ruff/node come from nixpkgs instead of a vendored npm install, per
  # nixpkgs' preference for an existing package on security-sensitive tools.
  #
  # arduino-language-server/arduino-cli/clangd stay vendored: nixpkgs has
  # no matching package (clangd tracks an LLVM 22 release candidate).

  # Placed as-is (download_arduino_ls.sh doesn't extract it either).
  arduinoLanguageServer = fetchurl {
    url = "https://github.com/arduino/arduino-language-server/releases/download/${arduinoLanguageServerVersion}/arduino-language-server_${arduinoLanguageServerVersion}_Linux_64bit.tar.gz";
    hash = "sha256-b4AnvfxC/Uj8gKJ0zaLMUgJSfe6Iwxt3UHiO9d6G3bs=";
  };

  # Placed as-is (download_arduino_cli.sh doesn't extract it either).
  arduinoCliLsp = fetchurl {
    url = "https://downloads.arduino.cc/arduino-cli/arduino-cli_${arduinoCliLspVersion}_Linux_64bit.tar.gz";
    hash = "sha256-OWtN19QFzhFrfJXAlBeEsAXZicUq395R2YP2bEsPlTE=";
  };

  # Re-tarred in postPatch: clangd needs clang-resource/ alongside it,
  # one level down in the upstream archive.
  clangdRaw = fetchurl {
    url = "https://github.com/arduino/clang-static-binaries/releases/download/${clangdVersion}/clangd_${clangdVersion}_Linux_64bit.tar.bz2";
    hash = "sha256-X/OJT2Rk8kxyDpOxbdw0pKPMU90cAOjnaZ4xZtg3kao=";
  };

  # Emoji SVGs for internal/emoji (blank icons otherwise); same pinned
  # tag as upstream's download_emojis.sh.
  notoEmoji = fetchFromGitHub {
    owner = "googlefonts";
    repo = "noto-emoji";
    tag = "v${notoEmojiVersion}";
    hash = "sha256-qngf8t5fLYAOtO2GMhbMv7I34RO/eYfNawW+Th/uaYQ=";
  };
in
buildGoModule (finalAttrs: {
  inherit pname version src;

  __structuredAttrs = true;

  # Drops the go:embed of resources_index/package_index.tar.bz2 so arduino-cli
  # fetches the board package index itself on first run. Not upstreamable:
  # upstream ships the index on purpose, to start offline on a fresh board.
  patches = [ ./remove-embedded-package-index.patch ];

  modRoot = "standalone-apps/app-lab-desktop";

  vendorHash = "sha256-2dsZn0EQwjVh9rpX1Va+yxXDlLwo5lldRXu86mVfo8Q=";

  nativeBuildInputs = [
    wails
    pkg-config
    nodejs_22
    yarn-berry_4 # provides "yarn" on PATH for wails build's internal install step
    autoPatchelfHook
    wrapGAppsHook3
  ];

  buildInputs = [
    gtk3
    webkitgtk_4_1
  ];

  # For patching arduino-flasher-cli.
  runtimeDependencies = [ stdenv.cc.cc.lib ];

  postPatch = ''
    export HOME=$TMPDIR
    touch .env
    touch standalone-apps/app-lab-desktop/frontend/.env

    # wails.json's own "frontend:install" is a no-op upstream; node_modules
    # is already built above, so just drop it in.
    cp -r ${frontendNodeModules}/node_modules ./node_modules
    chmod -R u+w ./node_modules # a vite plugin patches react-virtualized in place

    # Calls vite directly instead of "yarn build" (tsc && vite build):
    # tsc needs @types only a full monorepo install provides, "yarn build"
    # needs a matching .yarn/install-state.gz that isn't available here,
    # and .bin/vite's "#!/usr/bin/env node" shebang doesn't work in the
    # build sandbox (no /usr/bin/env).
    substituteInPlace standalone-apps/app-lab-desktop/wails.json \
      --replace-fail '"frontend:build": "yarn build"' '"frontend:build": "node ../../../node_modules/vite/bin/vite.js build"'

    resdir=standalone-apps/app-lab-desktop/internal/board/resources_linux_amd64
    mkdir -p "$resdir"
    cp ${serialDiscovery} "$resdir/serial-discovery_v${serialDiscoveryVersion}_Linux_64bit.tar.gz"
    cp ${mdnsDiscovery} "$resdir/mdns-discovery_v${mdnsDiscoveryVersion}_Linux_64bit.tar.gz"

    # InstallToolingIfMissing only needs an embedded resource named with an
    # "adb" prefix (any format codeclysm/extract recognizes); built from
    # nixpkgs' android-tools rather than Google's platform-tools binary,
    # whose distribution terms aren't plain Apache-2.0.
    tar -czhf "$resdir/adb-bundle.tar.gz" -C ${android-tools}/bin adb

    # `//go:embed all:assets` needs this dir to exist; its real content comes
    # from a private repo (see download_learn.sh), so the section ships empty
    # rather than failing the build. See meta.longDescription.
    mkdir -p standalone-apps/app-lab-desktop/internal/learn/assets
    touch standalone-apps/app-lab-desktop/internal/learn/assets/.keep

    tar xzf ${arduinoFlasherCli} -C "$resdir" arduino-flasher-cli LICENSE
    mv "$resdir/LICENSE" "$resdir/arduino-flasher-cli.LICENSE"
    autoPatchelf "$resdir/arduino-flasher-cli"

    # --- LSP resources for the AI assistant ---
    lspdir=standalone-apps/app-lab-desktop/internal/lsp/artifacts/resources/linux_amd64
    mkdir -p "$lspdir"/arduino/arduino-language-server
    mkdir -p "$lspdir"/arduino/arduino-cli
    mkdir -p "$lspdir"/arduino/clangd
    mkdir -p "$lspdir"/python/ruff
    mkdir -p "$lspdir"/python/pyright
    mkdir -p "$lspdir"/node
    mkdir -p "$lspdir"/typescript
    mkdir -p "$lspdir"/vscode-web

    cp ${arduinoLanguageServer} "$lspdir/arduino/arduino-language-server/arduino-language-server_${arduinoLanguageServerVersion}_Linux_64bit.tar.gz"
    cp ${arduinoCliLsp} "$lspdir/arduino/arduino-cli/arduino-cli_${arduinoCliLspVersion}_Linux_64bit.tar.gz"

    # -h: dereference symlinked bin/ entries so they survive extraction elsewhere.
    tar -czhf "$lspdir/python/ruff/ruff-x86_64-unknown-linux-gnu.tar.gz" -C ${ruff}/bin ruff
    tar -czhf "$lspdir/python/pyright/pyright-bundle.tar.gz" -C ${basedpyright}/bin basedpyright-langserver
    tar -czhf "$lspdir/typescript/typescript-bundle.tar.gz" -C ${typescript-language-server}/bin typescript-language-server
    tar -czhf "$lspdir/vscode-web/vscode-web-bundle.tar.gz" -C ${vscode-langservers-extracted}/bin vscode-html-language-server vscode-css-language-server
    tar -czhf "$lspdir/node/node-bundle.tar.gz" -C ${nodejs_24}/bin node

    # Matches download_clangd.sh's layout: clangd + clang-resource/ as
    # siblings, no wrapper directory.
    tar xjf ${clangdRaw} -C "$lspdir/arduino/clangd" --strip-components=1
    ( cd "$lspdir/arduino/clangd" && tar -czf clangd-bundle.tar.gz clangd clang-resource && rm -rf clangd clang-resource )

    # --- emoji SVGs, same steps as download_emojis.sh ---
    emojidir=standalone-apps/app-lab-desktop/internal/emoji/assets
    mkdir -p "$emojidir"
    find ${notoEmoji}/svg -type f -name '*.svg' -exec cp {} "$emojidir" \;
    find ${notoEmoji}/third_party/region-flags/waved-svg -type f -name '*.svg' -exec cp {} "$emojidir" \;
    chmod -R u+w "$emojidir"
    find "$emojidir" -name '*_1f3*.svg' -delete

    # os.Executable() returns the wrapped binary, not the
    # gappsWrapperArgs script; ARDUINO_APP_LAB_LAUNCHER below fixes
    # the .desktop entry the app writes to itself.
    substituteInPlace standalone-apps/app-lab-desktop/internal/app/lifecycle.go \
      --replace-fail 'execPath, err := os.Executable()' \
                     'execPath, err := os.Executable(); if p := os.Getenv("ARDUINO_APP_LAB_LAUNCHER"); p != "" { execPath = p }'
  '';

  # wails build, not go build: also compiles/embeds the frontend.
  buildPhase = ''
    runHook preBuild
    export HOME=$TMPDIR
    # -m skips "go mod tidy", which needs more from the module proxy
    # than vendorHash's plain "go mod download" and fails with GOPROXY=off.
    wails build -m -tags webkit2_41 -ldflags "-X main.version=${finalAttrs.version}"
    runHook postBuild
  '';

  installPhase = ''
    runHook preInstall
    mkdir -p $out/bin
    cp build/bin/ArduinoAppLab $out/bin/

    # Embedded gzip-compressed, invisible to Nix's reference scanner:
    # list them in plain text so they aren't GC'd from under an installed user.
    mkdir -p $out/nix-support
    printf '%s\n' ${basedpyright} ${typescript-language-server} ${vscode-langservers-extracted} ${ruff} ${nodejs_24} ${android-tools} > $out/nix-support/embedded-runtime-deps
    runHook postInstall
  '';

  # buildGoModule's checkPhase calls getGoDirs, a shell function its own
  # buildPhase defines; the wails build above replaces that phase, so the
  # phase would abort with "getGoDirs: command not found" without running
  # anything. Running the suite would need a hand-written checkPhase.
  doCheck = false;

  # Disables self-update (internal/update/update.go overwrites its own
  # binary in place, which fails against a read-only store anyway).
  # ".invalid" (RFC 2606) is well-formed enough to avoid a nil-updater
  # crash in api.go, but guaranteed to never resolve.
  preFixup = ''
    gappsWrapperArgs+=(
      --set ARDUINO_APP_LAB_UPDATE_URL "http://update-disabled.invalid"
      # Works around a Wayland Error 71 on some GPU/compositor setups.
      --set-default WEBKIT_DISABLE_DMABUF_RENDERER 1

      --set ARDUINO_APP_LAB_LAUNCHER "$out/bin/ArduinoAppLab"
    )
  '';

  meta = {
    description = "Desktop IDE for Arduino boards with onboard Linux (e.g. Ventuno Q)";
    longDescription = ''
      adb is built from source via nixpkgs' android-tools, not fetched as a
      prebuilt binary. Other embedded tools (the AI assistant's
      arduino-language-server, arduino-cli, clangd) remain unpatched upstream
      binaries, so `programs.nix-ld.enable = true;` is still required on the
      system running this package.

      The in-app "Learn" section is empty: its content is fetched upstream
      from a private Arduino repository, even in upstream's own official
      builds, so it can't be reproduced here.
    '';
    homepage = "https://github.com/arduino/arduino-app-lab";
    changelog = "https://github.com/arduino/arduino-app-lab/releases/tag/${finalAttrs.version}";
    license =
      with lib.licenses;
      AND [
        gpl3Only
        gpl3Plus
        agpl3Only
        bsd3
        asl20
        (WITH asl20 llvm-exception) # clangd
        publicDomain
      ];
    # Prebuilt binaries, not built from source (serial/mdns discovery,
    # flasher CLI, AI assistant's LSP/clangd/arduino-cli) — mirrors
    # upstream's download_*.sh. adb is the exception: built from source
    # via android-tools.
    sourceProvenance = [ lib.sourceTypes.binaryNativeCode ];
    platforms = [ "x86_64-linux" ];
    mainProgram = "ArduinoAppLab";
    maintainers = with lib.maintainers; [ dunkelamber ];
  };
})

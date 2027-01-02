{
  lib,
  stdenv,
  rustPackages_1_100,
  fetchFromGitHub,
  fetchurl,
  git,
  pkg-config,
  aws-lc,
  bubblewrap,
  cairo,
  fontconfig,
  freetype,
  glib,
  glib-networking,
  gsettings-desktop-schemas,
  libGL,
  libx11,
  libxcursor,
  libxi,
  libxkbcommon,
  libxrandr,
  mesa,
  openssl,
  sqlcipher,
  tzdata,
  versionCheckHook,
  vulkan-loader,
  wayland,
  wpewebkit,
  wrapGAppsNoGuiHook,
  xdg-dbus-proxy,
}:

let
  # Cargo.toml pins `rust-version = "1.100"`, so pin the Rust 1.100 toolchain here
  # instead of relying on the default `rustc` staying compatible.
  inherit (rustPackages_1_100) rustPlatform;

  version = "0.1.93";

  # `[patch.crates-io]` in Cargo.toml points at `third_party/gpui/<crate>`, which is not in
  # the release tarball: upstream makes it in scripts/gpui-patch.sh from the published GPUI
  # crates (plus the AccessKit AT-SPI crates and cosmic-text) and patches/gpui.patch. Do the
  # same here, so that the path dependencies (and therefore `cargoDeps`) see the patched
  # crates. The versions and hashes are the crates.io checksums gpui-patch.sh verifies.
  # On version update, re-check these versions and hashes against upstream's
  # scripts/gpui-patch.sh.
  # Version bumps are done manually: nix-update cannot see this package's fetcher
  # (top-level src is the patchedSrc derivation, not a fetcher). For each bump,
  # update the three fixed-output hashes (patchedSrc src, patchedSrc outputHash,
  # cargoHash) one at a time from the `got:` values of the fixed-output mismatch
  # errors.
  gpuiCrates = {
    gpui = {
      version = "0.3.0";
      hash = "sha256-ksiSFijjmCE4BIo/dZ0VYECkQMopnJmXeoRy5MMRA1w=";
    };
    gpui_platform_apple = {
      version = "0.3.0";
      hash = "sha256-QMZuXHYe3UcK8ABrKAZnFlvGYHZ+S68fQm7tYxXufFI=";
    };
    gpui_platform_linux = {
      version = "0.3.0";
      hash = "sha256-Zh8d28Pdd48IP0vf/JMd/BOtAsbUwba0NMS4XbzxL1E=";
    };
    gpui_platform_macos = {
      version = "0.3.0";
      hash = "sha256-yCSurbfXGNZAfHy2GRKESonpSAhUGURrZBr3N2V9Ov0=";
    };
    gpui_platform_windows = {
      version = "0.3.0";
      hash = "sha256-lSh6ioQUZ5f3gqNB+rtZZQy0M8skxbAnEUBsOlswtwA=";
    };
    gpui_renderer_d3d11 = {
      version = "0.3.0";
      hash = "sha256-RdF3qbtRss6OxAIJuJvuRj2VceTLaERUbuhFVRLgdEc=";
    };
    gpui_renderer_wgpu = {
      version = "0.3.0";
      hash = "sha256-ThjGHtb8jFh4ihTYRxOKYB+A41KYx6UcA+UGNiSrGmA=";
    };
    accesskit_unix = {
      version = "0.22.1";
      hash = "sha256-A+FW7TgC417v6JTvJnG8bIiTA9in4RC14bSPUEuRNi8=";
    };
    accesskit_atspi_common = {
      version = "0.19.1";
      hash = "sha256-Aj2g5Ql/Rt9wktUoCwLvubv42TKY2uztQmUkY+NX1jY=";
    };
    cosmic-text = {
      version = "0.19.0";
      hash = "sha256-vhe2iFENk0zhP0iivrpwDhFYPigeD9qZwiuyVqFO2nM=";
    };
  };

  patchedSrc = stdenv.mkDerivation {
    pname = "nimbra-source";
    inherit version;

    __structuredAttrs = true;
    strictDeps = true;

    src = fetchFromGitHub {
      owner = "nimbra-mail";
      repo = "desktop";
      tag = "v${version}";
      hash = "sha256-q61mtmoo49ZHio6CXVLCgx8lBb0SMkgB7QHGsoAHlr0=";
    };

    nativeBuildInputs = [ git ];

    dontUnpack = true;
    # The tree holds upstream's scripts, whose shebangs must stay as they are: patching them
    # would make this fixed-output derivation reference the store.
    dontFixup = true;

    outputHashMode = "recursive";
    outputHash = "sha256-nsQCug13W2ETvBgrtatZ2dMdwKrk9y/t5s52pcN3TZk=";

    buildPhase = ''
      runHook preBuild

      cp -r --no-preserve=mode,ownership $src source
      mkdir -p source/third_party/gpui
      unpack_gpui_crate() {
        tar -xzf "$1" -C source/third_party/gpui
        mv "source/third_party/gpui/$2-$3" "source/third_party/gpui/$2"
        rm -f "source/third_party/gpui/$2/.cargo_vcs_info.json"
      }
      ${lib.concatStringsSep "\n" (
        lib.mapAttrsToList (
          name: crate:
          "unpack_gpui_crate ${
            fetchurl {
              url = "https://static.crates.io/crates/${name}/${name}-${crate.version}.crate";
              inherit (crate) hash;
            }
          } ${name} ${crate.version}"
        ) gpuiCrates
      )}

      cd source
      git init --quiet
      git apply --whitespace=nowarn patches/gpui.patch
      rm -rf .git
      cd ..

      runHook postBuild
    '';

    installPhase = ''
      runHook preInstall

      mkdir -p $out
      cp -r source/. $out

      runHook postInstall
    '';
  };
in
rustPlatform.buildRustPackage (finalAttrs: {
  pname = "nimbra";
  inherit version;

  __structuredAttrs = true;

  # The test suite reads GPUI's debug selectors and bounds, which GPUI only records in
  # debug builds. Upstream runs `cargo test` in the debug profile as well.
  checkType = "debug";

  src = patchedSrc;

  cargoHash = "sha256-U2ogTFhT/xHBUX58505BunCUl0UKWyx5lxX6IMYdsqc=";

  nativeCheckInputs = [ tzdata ];

  # nimbra has no --version flag and starts its window instead; nimbra-mcp prints the
  # version and exits before it needs a display or a home directory.
  nativeInstallCheckInputs = [ versionCheckHook ];
  doInstallCheck = true;
  versionCheckProgram = "${placeholder "out"}/bin/nimbra-mcp";
  versionCheckProgramArg = "--version";

  # A test resolves an IANA zone (America/New_York) through jiff, which reads the time zone
  # database from TZDIR; there is no /usr/share/zoneinfo in the build sandbox.
  env.TZDIR = "${tzdata}/share/zoneinfo";

  # build.rs prepends $NIMBRA_WPE_DIR/lib/pkgconfig to the pkg-config search and fails the
  # build if WPE WebKit is still not found; it is a hard requirement signal, not a fallback.
  env.NIMBRA_WPE_DIR = "${lib.getDev wpewebkit}";

  nativeBuildInputs = [
    pkg-config
    wrapGAppsNoGuiHook
  ];

  # Upstream renders HTML email through WPE WebKit: build.rs pkg-configs
  # wpe-webkit-2.0, wpe-platform-2.0 and wpe-platform-headless-2.0 and
  # compiles its WPE glue library when they are found. nixpkgs provides
  # them through wpewebkit, so this build includes embedded web views.
  buildInputs = [
    aws-lc
    # Not linked directly; kept because its propagated libxcb dev output is
    # needed at link time (removing it fails with: cannot find -lxcb).
    cairo
    fontconfig
    freetype
    glib
    glib-networking
    gsettings-desktop-schemas
    libGL
    mesa
    libx11
    libxkbcommon
    libxcursor
    libxi
    libxrandr
    openssl
    # nimbra-core builds rusqlite with the bundled-sqlcipher feature; the cargo setup
    # hook sets LIBSQLITE3_SYS_USE_PKG_CONFIG, so the system SQLCipher is linked instead.
    sqlcipher
    vulkan-loader
    # gpui's Wayland backend and wgpu renderer dlopen libwayland-client.so.0, libvulkan.so.1
    # and libEGL.so.1 at runtime; they must be in the closure's RUNPATH.
    wayland
    wpewebkit
  ];

  # upstream's WPE sandbox hardcodes host paths for bubblewrap and xdg-dbus-proxy
  postPatch = ''
    substituteInPlace src/webview/wpe/sandbox.rs \
      --replace-fail /usr/bin/bwrap ${lib.getExe bubblewrap} \
      --replace-fail /usr/bin/xdg-dbus-proxy ${lib.getExe xdg-dbus-proxy}
  '';

  # The app hardcodes its own app id: ~/.local/share/applications/com.riangle.nimbra.desktop
  # is how it registers as the mail handler, opens at login and shows notifications, so it
  # ships the desktop file, the AppStream metainfo and the icons upstream keeps in linux/.
  # Lay them out the way scripts/bundle-linux.sh does.
  postInstall = ''
    appId=com.riangle.nimbra
    install -Dm644 "linux/$appId.desktop" "$out/share/applications/$appId.desktop"
    install -Dm644 "linux/$appId.metainfo.xml" "$out/share/metainfo/$appId.metainfo.xml"
    for icon in linux/icons/*/"$appId.png"; do
      size=$(basename "$(dirname "$icon")")
      install -Dm644 "$icon" "$out/share/icons/hicolor/$size/apps/$appId.png"
    done
    # build.rs compiles the WPE glue into libnimbra_wpe.so beside the program; relative to
    # the wrapped binary, the loader looks for it in $out/lib/nimbra first (as
    # scripts/bundle-linux.sh lays it out). Select the release artifact, not a debug copy
    # left by the check phase.
    install -Dm755 "$(find target -path '*release*' -name 'libnimbra_wpe.so' -type f -print -quit)" "$out/lib/nimbra/libnimbra_wpe.so"
    # cargoInstallHook also sweeps built libraries into $out/lib; that stray copy has an
    # unresolvable rpath and sits where the loader never looks.
    rm -f "$out/lib/libnimbra_wpe.so"
  '';

  # fixupPhase's patchelf --shrink-rpath drops RUNPATH entries that are not direct
  # DT_NEEDED dependencies, so re-add the dlopened library paths after it runs. The
  # GApps wrapper has moved the real binary to .nimbra-wrapped by now.
  postFixup = ''
    patchelf --add-rpath ${
      lib.makeLibraryPath [
        libGL
        mesa
        vulkan-loader
        wayland
      ]
    } $out/bin/.nimbra-wrapped
    # The glue is dlopened, so fixupPhase does not see its DT_NEEDED (WPE WebKit, GLib,
    # GObject and GIO); give it an explicit RUNPATH to resolve them.
    patchelf --set-rpath ${
      lib.makeLibraryPath [
        wpewebkit
        glib
      ]
    } $out/lib/nimbra/libnimbra_wpe.so
  '';

  meta = {
    changelog = "https://github.com/nimbra-mail/desktop/releases/tag/v${finalAttrs.version}";
    description = "Desktop email client";
    homepage = "https://github.com/nimbra-mail/desktop";
    # Upstream ships APP_STORE_EXCEPTION.md (a GPLv3 section 7 additional permission)
    # which nixpkgs does not model, so gpl3Plus is the conventional approximation.
    license = lib.licenses.gpl3Plus;
    maintainers = with lib.maintainers; [
      m1m3-50
      amz-x
    ];
    # Upstream also builds for macOS and Windows.
    platforms = lib.platforms.linux;
    mainProgram = "nimbra";
  };
})

{
  lib,
  stdenv,
  rustPackages_1_100,
  fetchFromGitHub,
  fetchurl,
  git,
  pkg-config,
  aws-lc,
  cairo,
  fontconfig,
  freetype,
  gdk-pixbuf,
  glib,
  gtk3,
  libGL,
  libsoup_3,
  libx11,
  libxcursor,
  libxi,
  libxkbcommon,
  libxrandr,
  mesa,
  openssl,
  pango,
  sqlcipher,
  tzdata,
  versionCheckHook,
  vulkan-loader,
  webkitgtk_4_1,
  wayland,
}:

let
  # Cargo.toml pins `rust-version = "1.100"`, so pin the Rust 1.100 toolchain here
  # instead of relying on the default `rustc` staying compatible.
  inherit (rustPackages_1_100) rustPlatform;

  version = "0.1.87";

  # `[patch.crates-io]` in Cargo.toml points at `third_party/gpui/<crate>`, which is not in
  # the release tarball: upstream makes it in scripts/gpui-patch.sh from the published GPUI
  # crates (plus the AccessKit AT-SPI crates and cosmic-text) and patches/gpui.patch. Do the
  # same here, so that the path dependencies (and therefore `cargoDeps`) see the patched
  # crates. The versions and hashes are the crates.io checksums gpui-patch.sh verifies.
  # On version update, re-check these versions and hashes against upstream's
  # scripts/gpui-patch.sh.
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
      hash = "sha256-xFM+awWXZwF5jBTsz1vVqvB7MFF2mPI05+EUA+R/Bas=";
    };

    nativeBuildInputs = [ git ];

    dontUnpack = true;
    # The tree holds upstream's scripts, whose shebangs must stay as they are: patching them
    # would make this fixed-output derivation reference the store.
    dontFixup = true;

    outputHashMode = "recursive";
    outputHash = "sha256-Drexp0E+5NOGy6Dw52bRvzHWLzBjE/Mqud8fbeAzGaU=";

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

  cargoHash = "sha256-+hjWWNH99Ag2z+cIZABUf+NrPRKahaAH8tfdG5E51e0=";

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

  nativeBuildInputs = [ pkg-config ];

  buildInputs = [
    aws-lc
    cairo
    fontconfig
    freetype
    gdk-pixbuf
    glib
    gtk3
    libGL
    mesa
    libsoup_3
    libx11
    libxkbcommon
    libxcursor
    libxi
    libxrandr
    openssl
    pango
    # nimbra-core builds rusqlite with the bundled-sqlcipher feature; the cargo setup
    # hook sets LIBSQLITE3_SYS_USE_PKG_CONFIG, so the system SQLCipher is linked instead.
    sqlcipher
    vulkan-loader
    webkitgtk_4_1
    # gpui's Wayland backend and wgpu renderer dlopen libwayland-client.so.0, libvulkan.so.1
    # and libEGL.so.1 at runtime; they must be in the closure's RUNPATH.
    wayland
  ];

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
  '';

  # fixupPhase's patchelf --shrink-rpath drops RUNPATH entries that are not direct
  # DT_NEEDED dependencies, so re-add the dlopened library paths after it runs.
  postFixup = ''
    patchelf --add-rpath ${
      lib.makeLibraryPath [
        libGL
        mesa
        vulkan-loader
        wayland
      ]
    } $out/bin/nimbra
  '';

  meta = {
    changelog = "https://github.com/nimbra-mail/desktop/releases/tag/v${finalAttrs.version}";
    description = "Desktop email client";
    homepage = "https://github.com/nimbra-mail/desktop";
    # Upstream ships APP_STORE_EXCEPTION.md (a GPLv3 section 7 additional permission)
    # which nixpkgs does not model, so gpl3Plus is the conventional approximation.
    license = lib.licenses.gpl3Plus;
    maintainers = with lib.maintainers; [ m1m3-50 ];
    # Upstream also builds for macOS and Windows; WebKitGTK is Linux's web view.
    platforms = lib.platforms.linux;
    mainProgram = "nimbra";
  };
})

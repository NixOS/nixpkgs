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
  vulkan-loader,
  webkitgtk_4_1,
  wayland,
}:

let
  # Cargo.toml pins `rust-version = "1.100"`, one minor release ahead of the default
  # `rustc` in nixpkgs, so build with the Rust 1.100 toolchain rather than forcing the
  # build through with `--ignore-rust-version`.
  inherit (rustPackages_1_100) rustPlatform;

  version = "0.1.74";
  gpuiVersion = "0.3.0";

  # `[patch.crates-io]` in Cargo.toml points at `third_party/gpui/<crate>`, which is not in
  # the release tarball: upstream makes it in scripts/gpui-patch.sh from the published GPUI
  # crates plus patches/gpui.patch. Do the same here, so that the path dependencies (and
  # therefore `cargoDeps`) see the patched crates. The hashes are the crates.io checksums
  # gpui-patch.sh verifies.
  # On version update, re-check `gpuiVersion` and these six crate hashes against upstream's
  # scripts/gpui-patch.sh.
  gpuiCrateHashes = {
    gpui = "sha256-ksiSFijjmCE4BIo/dZ0VYECkQMopnJmXeoRy5MMRA1w=";
    gpui_platform_apple = "sha256-QMZuXHYe3UcK8ABrKAZnFlvGYHZ+S68fQm7tYxXufFI=";
    gpui_platform_linux = "sha256-Zh8d28Pdd48IP0vf/JMd/BOtAsbUwba0NMS4XbzxL1E=";
    gpui_platform_macos = "sha256-yCSurbfXGNZAfHy2GRKESonpSAhUGURrZBr3N2V9Ov0=";
    gpui_platform_windows = "sha256-lSh6ioQUZ5f3gqNB+rtZZQy0M8skxbAnEUBsOlswtwA=";
    gpui_renderer_d3d11 = "sha256-RdF3qbtRss6OxAIJuJvuRj2VceTLaERUbuhFVRLgdEc=";
  };

  patchedSrc = stdenv.mkDerivation {
    pname = "nimbra-source";
    inherit version;

    src = fetchFromGitHub {
      owner = "nimbra-mail";
      repo = "desktop";
      tag = "v${version}";
      hash = "sha256-CEbaoLiihCvoLp5XQO0bODoDhJTUxhdpEL6NEuXidOM=";
    };

    nativeBuildInputs = [ git ];

    dontUnpack = true;
    # The tree holds upstream's scripts, whose shebangs must stay as they are: patching them
    # would make this fixed-output derivation reference the store.
    dontFixup = true;

    outputHashMode = "recursive";
    outputHash = "sha256-x0h/rDCnNZtKk7kUTIfKucHbIwVg5AZml2jtEGrmXgA=";

    buildPhase = ''
      runHook preBuild

      cp -r --no-preserve=mode,ownership $src source
      mkdir -p source/third_party/gpui
      unpack_gpui_crate() {
        tar -xzf "$1" -C source/third_party/gpui
        mv "source/third_party/gpui/$2-${gpuiVersion}" "source/third_party/gpui/$2"
        rm -f "source/third_party/gpui/$2/.cargo_vcs_info.json"
      }
      ${lib.concatStringsSep "\n" (
        lib.mapAttrsToList (
          name: hash:
          "unpack_gpui_crate ${
            fetchurl {
              url = "https://static.crates.io/crates/${name}/${name}-${gpuiVersion}.crate";
              inherit hash;
            }
          } ${name}"
        ) gpuiCrateHashes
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

  src = patchedSrc;

  cargoHash = "sha256-9dYbmEOXQvbe0cewWWLKy1hdSxtXQXadiru2ECAfr9c=";

  nativeCheckInputs = [ tzdata ];

  # This test races a sidebar fold animation (280 ms, frozen at its start frame under
  # GPUI's test clock until the fold window expires) against the drag scroll reaching the
  # list's old extent. In the release-profile check run the scroll is fast enough to hit
  # the old extent first and stop at its end; upstream's debug `cargo test` frames are slow
  # enough that the fold window has already expired and the test sees the final extent.
  # Re-evaluate this skip on each version bump: `--skip` is a substring filter, so if upstream
  # renames the test the skip silently matches nothing and the test runs again.
  checkFlags = [
    "--skip"
    "app::app_tests::a_row_held_at_the_sidebars_edge_scrolls_it"
  ];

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
    description = "Calm, fast email client";
    homepage = "https://github.com/nimbra-mail/desktop";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [ m1m3-50 ];
    # Upstream also builds for macOS and Windows; WebKitGTK is Linux's web view.
    platforms = lib.platforms.linux;
    mainProgram = "nimbra";
  };
})

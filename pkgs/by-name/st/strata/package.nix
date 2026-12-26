{
  alsa-lib,
  bubblewrap,
  cairo,
  coreutils,
  fetchFromGitHub,
  ffmpeg,
  ffmpegthumbnailer,
  fontconfig,
  gdk-pixbuf,
  glib,
  gsettings-desktop-schemas,
  imagemagick,
  lib,
  libpulseaudio,
  libraw,
  librsvg,
  libx11,
  libxcb,
  libxcursor,
  libxi,
  libxkbcommon,
  libxrandr,
  nix-update-script,
  pkg-config,
  poppler,
  runCommand,
  rustPlatform,
  shared-mime-info,
  squashfs-tools,
  util-linux,
  vulkan-loader,
  wayland,
  wrapGAppsNoGuiHook,
  xdg-terminal-exec,
  xdg-utils,
  rarSupport ? false,
}:

let
  helpers = [
    ffmpeg
    ffmpegthumbnailer
    imagemagick
    (lib.getBin libraw)
    squashfs-tools
    util-linux
    coreutils
    (lib.getBin fontconfig)
  ];

  # Loaded at run time, by name: the window system's client libraries, the GPU loader,
  # Fontconfig, and the sound servers' client libraries.
  loadedLibraries = [
    wayland
    libxkbcommon
    vulkan-loader
    fontconfig
    libpulseaudio
    alsa-lib
    libx11
    libxcursor
    libxi
    libxrandr
    libxcb
  ];

  # Separate derivations holding only service files that point at the wrapped binary,
  # so a configuration enables each integration deliberately instead of every install
  # claiming the FileManager1 bus name.
  integrationFiles =
    name: strata: files:
    runCommand "strata-${name}" { strata = lib.getExe strata; } (
      lib.concatMapStrings (
        { source, target }:
        ''
          install -Dm644 ${source} "$out/${target}"
          substituteInPlace "$out/${target}" \
            --replace-quiet /usr/bin/strata "$strata" \
            --replace-quiet @STRATA_EXECUTABLE@ "$strata"
        ''
      ) files
    );
in
rustPlatform.buildRustPackage (finalAttrs: {
  __structuredAttrs = true;

  pname = "strata";
  version = "1.5.0";

  src = fetchFromGitHub {
    owner = "lgse";
    repo = "strata";
    tag = "v${finalAttrs.version}";
    hash = "sha256-rOMz244aGPRDJGiRu1cJUjhLnPeSSp02zn21qIjR4Yo=";
  };

  cargoHash = "sha256-wBzfCGiVC51weyghLiNkpmL7db3C/MCBoWZw3Q2bVxU=";

  # Upstream makes embedded non-free UnRAR optional; keep the default package free.
  buildNoDefaultFeatures = !rarSupport;

  nativeBuildInputs = [
    pkg-config
    wrapGAppsNoGuiHook
  ];

  buildInputs = [
    cairo
    fontconfig
    gdk-pixbuf
    glib
    gsettings-desktop-schemas
    librsvg
    libxkbcommon
    poppler
    wayland
  ];

  env = {
    STRATA_BUILD_KIND = "stable";
    # Keep the resolved release commit in sync when updating the version.
    STRATA_BUILD_COMMIT = "bdd56a345c6bf255aa4078e33f67106e7b21994d";
    STRATA_RELEASE_TAG = "v${finalAttrs.version}";
    # Distribution packages deliver updates; the in-app updater would query the AUR.
    STRATA_UPDATER = "disabled";
    # Store paths change on every update, so this package ships the integration files.
    STRATA_INTEGRATIONS = "package";
    STRATA_SANDBOX_GDK_PIXBUF_MODULE_FILE = "${lib.getOutput "out" librsvg}/${gdk-pixbuf.binaryDir}/loaders.cache";
    STRATA_SANDBOX_PATH = lib.makeBinPath helpers;
    STRATA_SANDBOX_ROOT = "/nix/store";
    STRATA_SANDBOX_PRLIMIT = "${lib.getBin util-linux}/bin/prlimit";
    STRATA_TRUSTED_COMMAND_PATH = lib.makeBinPath (
      helpers
      ++ [
        bubblewrap
        xdg-utils
      ]
    );
  };

  preFixup = ''
    gappsWrapperArgs+=(
      --prefix PATH : ${
        lib.makeBinPath (
          helpers
          ++ [
            bubblewrap
            xdg-terminal-exec
            xdg-utils
          ]
        )
      }
      --prefix XDG_DATA_DIRS : ${shared-mime-info}/share
    )
  '';

  postInstall = ''
    install -Dm644 data/io.github.lgse.Strata.desktop \
      "$out/share/applications/io.github.lgse.Strata.desktop"
    install -Dm644 data/icons/scalable/apps/io.github.lgse.Strata.svg \
      "$out/share/icons/hicolor/scalable/apps/io.github.lgse.Strata.svg"

    cp -r data/plugins "$out/share/strata/plugins"
    install -Dm644 nix/install-source.toml "$out/share/strata/install-source.toml"

    install -d "$out/share/licenses/strata"
    install -m644 LICENSE THIRD_PARTY_LICENSES.md data/licenses/*.txt \
      "$out/share/licenses/strata/"
  '';

  # After the fixup phase has shrunk the run path to what the binary links.
  postFixup = ''
    patchelf --add-rpath "${lib.makeLibraryPath loadedLibraries}" "$out/bin/.strata-wrapped"
  '';

  # Upstream workspace tests need an isolated environment and run separately via `mise run test`.
  doCheck = false;

  doInstallCheck = true;

  installCheckPhase = ''
    runHook preInstallCheck

    test -x "$out/bin/strata"
    test -x "$out/bin/.strata-wrapped"
    test -x "${lib.getBin libraw}/bin/simple_dcraw"
    test -x "${lib.getBin libraw}/bin/raw-identify"
    test -x "${lib.getBin xdg-terminal-exec}/bin/xdg-terminal-exec"
    test -d "$out/share/strata/plugins"
    test -f "$out/share/strata/plugins/strata.git-status/manifest.toml"
    cmp nix/install-source.toml "$out/share/strata/install-source.toml"
    grep -Fx 'Exec=strata %U' \
      "$out/share/applications/io.github.lgse.Strata.desktop"
    if [ -e "$out/share/dbus-1/services/io.github.lgse.Strata.FileManager1.service" ]; then
      echo "FileManager1 must remain opt-in" >&2
      exit 1
    fi

    runHook postInstallCheck
  '';

  passthru = {
    fileChooserPortal = integrationFiles "file-chooser-portal" finalAttrs.finalPackage [
      {
        source = "${finalAttrs.src}/data/portal/strata.portal";
        target = "share/xdg-desktop-portal/portals/strata.portal";
      }
      {
        source = "${finalAttrs.src}/data/portal/org.freedesktop.impl.portal.desktop.strata.service.in";
        target = "share/dbus-1/services/org.freedesktop.impl.portal.desktop.strata.service";
      }
    ];
    fileManagerService = integrationFiles "file-manager-service" finalAttrs.finalPackage [
      {
        source = "${finalAttrs.src}/data/io.github.lgse.Strata.FileManager1.service";
        target = "share/dbus-1/services/io.github.lgse.Strata.FileManager1.service";
      }
    ];
    # nix-update does not refresh STRATA_BUILD_COMMIT; update it to the release commit.
    updateScript = nix-update-script { };
  };

  meta = {
    changelog = "https://github.com/lgse/strata/releases/tag/${finalAttrs.src.tag}";
    description = "Fast, keyboard-first file manager for Linux";
    homepage = "https://stratafiles.io/";
    license = [ lib.licenses.mit ] ++ lib.optional rarSupport lib.licenses.unfreeRedistributable;
    mainProgram = "strata";
    maintainers = [ lib.maintainers.Shangshui0302 ];
    platforms = [
      "x86_64-linux"
      "aarch64-linux"
    ];
    sourceProvenance = [ lib.sourceTypes.fromSource ];
  };
})

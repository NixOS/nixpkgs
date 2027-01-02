{
  lib,
  stdenv,
  cmake,
  ninja,
  pkg-config,
  fetchFromGitHub,
  wayland-scanner,
  wayland,
  wayland-protocols,
  libdrm,
  openssl,
  pipewire,
  systemd,
  libei,
  pam,
  makeWrapper,
  # dlopen()ed at runtime
  cairo,
  pango,
  glib,
  libxkbcommon,
  curl,
  libva-minimal,
  x264,
  openh264,
  wl-clipboard,
  libnotify,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "tailremote";
  version = "2.5.1";

  src = fetchFromGitHub {
    owner = "LewisOrton";
    repo = "tailremote";
    tag = "v${finalAttrs.version}";
    hash = "sha256-r12cGO6ju5S2a7cC3HIcKVmNIO1zWyftm019LPb5v6U=";
  };

  strictDeps = true;
  __structuredAttrs = true;

  nativeBuildInputs = [
    cmake
    ninja
    pkg-config
    wayland-scanner
    makeWrapper
  ];

  buildInputs = [
    wayland
    wayland-protocols
    libdrm
    openssl
    pipewire
    systemd
    libei
    pam
  ];

  # The Linux host is built from the linux/ subdirectory; it pulls in the
  # sibling tailrtc/ and shared/ trees via add_subdirectory().
  cmakeDir = "../linux";

  cmakeFlags = [
    "-DTAILREMOTE_VERSION=${finalAttrs.version}"
    "-DBUILD_TESTING=OFF"
    # The build uses LTO, which needs the plugin-aware gcc wrappers for
    # archiving rather than the plain binutils ar/ranlib.
    "-DCMAKE_AR=${stdenv.cc.cc}/bin/gcc-ar"
    "-DCMAKE_RANLIB=${stdenv.cc.cc}/bin/gcc-ranlib"
  ];

  postPatch = ''
    # Make the static web assets discoverable from the Nix store.
    substituteInPlace linux/src/main.c \
      --replace-fail '"/usr/local/share/tailremote/web",' \
        '"${placeholder "out"}/share/tailremote/web",'

    # Upstream only trusts a tailscale CLI under /usr{,/local}/bin and rejects
    # any parent directory with the group-write bit. NixOS installs tailscale
    # into the system profile (/run/current-system/sw/bin, a symlink into
    # /nix/store), and /nix/store itself is 1775 root:nixbld, so every
    # candidate is rejected and `tailscale serve` never runs. Probe the system
    # profile, treat /nix/store as trusted (root-owned and content-addressed;
    # the group-write bit only lets nixbld add new entries), and hand the
    # *unresolved* path to exec: nixpkgs' tailscale is a multiplexed binary
    # that picks CLI vs daemon mode from argv[0], so realpath()ing it first
    # would run `tailscale status` as the daemon.
    substituteInPlace linux/src/tr_tailscale.c \
      --replace-fail '        "/usr/bin/tailscale",' '        "/run/current-system/sw/bin/tailscale",
        "/usr/bin/tailscale",' \
      --replace-fail 'st.st_uid != 0 || (st.st_mode & 0022) != 0) {' 'st.st_uid != 0 ||
            ((st.st_mode & 0022) != 0 && strcmp(dir, "/nix/store") != 0)) {' \
      --replace-fail 'int n = snprintf(out, cap, "%s", resolved);' 'int n = snprintf(out, cap, "%s", cand);'
  '';

  # Upstream's CMake project has no install() rules.
  installPhase = ''
    runHook preInstall

    install -Dm755 tailremote $out/bin/tailremote

    install -Dm644 ${finalAttrs.src}/linux/packaging/tailremote-host.service \
      $out/lib/systemd/user/tailremote-host.service
    install -Dm644 ${finalAttrs.src}/linux/packaging/tailremote.desktop \
      $out/share/applications/tailremote.desktop
    install -Dm755 ${finalAttrs.src}/linux/packaging/waybar-tailremote.sh \
      $out/share/tailremote/waybar-tailremote.sh

    mkdir -p $out/share/tailremote/web
    cp -r ${finalAttrs.src}/web/. $out/share/tailremote/web/
    install -Dm644 ${finalAttrs.src}/web/icon.svg \
      $out/share/icons/hicolor/scalable/apps/tailremote.svg

    runHook postInstall
  '';

  postFixup = ''
    substituteInPlace $out/lib/systemd/user/tailremote-host.service \
      --replace-fail '/usr/bin/tailremote' "$out/bin/tailremote"
    substituteInPlace $out/share/applications/tailremote.desktop \
      --replace-fail '/usr/bin/tailremote' "$out/bin/tailremote"

    wrapProgram $out/bin/tailremote \
      --prefix LD_LIBRARY_PATH : ${
        lib.makeLibraryPath [
          cairo
          pango
          glib
          libxkbcommon
          curl
          libva-minimal
          x264
          openh264
          pam
        ]
      } \
      --prefix PATH : ${
        lib.makeBinPath [
          wl-clipboard
          libnotify
        ]
      }
  '';

  meta = {
    description = "Remote desktop host for Wayland and Tailscale";
    longDescription = ''
      TailRemote is a native, low-latency remote desktop host for Wayland
      compositors (Hyprland, Sway, GNOME, KDE Plasma). It streams the screen
      as hardware-accelerated HEVC/H.264 over WebRTC to any browser, using
      Tailscale or a LAN/VPN connection.
    '';
    homepage = "https://tailremote.com";
    license = lib.licenses.agpl3Only;
    maintainers = [ lib.maintainers.manojmanivannan ];
    mainProgram = "tailremote";
    platforms = lib.platforms.linux;
  };
})

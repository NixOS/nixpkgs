{
  lib,
  stdenv,
  fetchFromGitLab,
  callPackage,
  meson,
  ninja,
  pkg-config,
  python3,
  wayland-scanner,
  wrapGAppsHook3,
  libinput,
  gobject-introspection,
  mutter,
  gnome-desktop,
  glib,
  gtk3,
  json-glib,
  wayland,
  libdrm,
  libxkbcommon,
  wlroots_0_20,
  libxcb-wm,
  nix-update-script,
  nixosTests,
  testers,
  gmobile,
}:

let
  # Derived from subprojects/gvdb.wrap
  gvdb = fetchFromGitLab {
    domain = "gitlab.gnome.org";
    owner = "GNOME";
    repo = "gvdb";
    rev = "4758f6fb7f889e074e13df3f914328f3eecb1fd3";
    hash = "sha256-4mqoHPlrMPenoGPwDqbtv4/rJ/uq9Skcm82pRvOxNIk=";
  };
in
stdenv.mkDerivation (finalAttrs: {
  pname = "phoc";
  version = "0.59.0";

  src = fetchFromGitLab {
    domain = "gitlab.gnome.org";
    group = "World";
    owner = "Phosh";
    repo = "phoc";
    tag = "v${finalAttrs.version}";
    hash = "sha256-yqoGrkkHNBwUwtq29h5zQiIK4puj3B6Wmxvi/vqWOY4=";
  };

  nativeBuildInputs = [
    gobject-introspection
    meson
    ninja
    pkg-config
    python3
    wayland-scanner
    wrapGAppsHook3
  ];

  buildInputs = [
    libdrm.dev
    libxkbcommon
    libinput
    glib
    gtk3
    gnome-desktop
    # For keybindings settings schemas
    mutter
    json-glib
    wayland
    finalAttrs.wlroots
    libxcb-wm
    gmobile
  ];

  postPatch = ''
    ln -s ${gvdb} subprojects/gvdb
  '';

  mesonFlags = [ "-Dembed-wlroots=disabled" ];

  # Phoc needs its own wlroots patches (text-input-v3 version 2, layer-shell revert).
  # Keep in sync with diff_files in subprojects/wlroots.wrap.
  wlroots = wlroots_0_20.overrideAttrs (old: {
    patches =
      (old.patches or [ ])
      ++ map (p: "${finalAttrs.src}/subprojects/packagefiles/wlroots/${p}") [
        "text-input-v2/0001-text-input-v3-Introduce-version.patch"
        "text-input-v2/0002-text-input-Add-version-2-events.patch"
        "text-input-v2/0003-text-input-v3-Add-version-2-requests.patch"
        "text-input-v2/0004-text-input-v3-Bump-protocol-version-to-2.patch"
        "0001-Revert-layer-shell-error-on-0-dimension-without-anch.patch"
      ];
  });

  passthru = {
    tests.phosh = nixosTests.phosh;
    tests.version = testers.testVersion {
      package = finalAttrs.finalPackage;
    };
    tests.dependency-versions = callPackage ./test-dependency-versions.nix { inherit gvdb; };
    updateScript = nix-update-script {
      extraArgs = [
        "--url=https://gitlab.gnome.org/api/v4/projects/World%2FPhosh%2Fphoc/repository/archive.tar.gz?sha=HEAD"
      ];
    };
  };

  meta = {
    description = "Wayland compositor for mobile phones like the Librem 5";
    mainProgram = "phoc";
    homepage = "https://gitlab.gnome.org/World/Phosh/phoc";
    license = lib.licenses.gpl3Plus;
    maintainers = with lib.maintainers; [
      zhaofengli
      armelclo
    ];
    platforms = lib.platforms.linux;
  };
})

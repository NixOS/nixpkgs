{
  deltachat-rpc-server,
  fetchFromGitHub,
  glib,
  gtk4,
  json-glib,
  lib,
  libadwaita,
  libseccomp,
  libsecret,
  libzip,
  meson,
  ninja,
  nix-update-script,
  pkg-config,
  stdenv,
  vala,
  gst_all_1,
  webkitgtk_6_0,
  wrapGAppsHook4,
}:

let
  glottie = fetchFromGitHub {
    owner = "trufae";
    repo = "glottie";
    rev = "64c6f9ee2001b0a7b2fdd83fb061c7357b3dc268";
    hash = "sha256-7OcAhGZoa8/By7KfCbAb7SGpXpH7I0BMlhsrgMwsWI0=";
    meta.license = lib.licenses.mit;
  };
in
stdenv.mkDerivation (finalAttrs: {
  pname = "parla";
  version = "0.13.0";
  __structuredAttrs = true;
  strictDeps = true;

  src = fetchFromGitHub {
    owner = "trufae";
    repo = "parla";
    tag = finalAttrs.version;
    hash = "sha256-nixN71YYgH7IYnIu0afTOd7anBv9QOLoEnytj8PM5p0=";
  };

  postPatch = ''
    grep -qF '${glottie.rev}' subprojects/glottie.wrap \
      || (echo "error: glottie revision does not match glottie.wrap" && exit 1)

    ln -s ${glottie} subprojects/glottie
  '';

  nativeBuildInputs = [
    meson
    ninja
    pkg-config
    vala
    wrapGAppsHook4
  ];

  mesonFlags = [
    "-Drpc_server_path=${lib.getExe deltachat-rpc-server}"
  ];

  buildInputs = [
    glib
    gtk4
    json-glib
    libadwaita
    libseccomp
    libsecret
    libzip
    webkitgtk_6_0
  ]
  ++ (with gst_all_1; [
    gstreamer
    gst-plugins-base
    gst-plugins-good
    gst-plugins-bad
  ]);

  passthru.updateScript = nix-update-script { };

  meta = {
    changelog = "https://github.com/trufae/parla/releases/tag/${finalAttrs.src.tag}";
    description = "Native Gnome DeltaChat client";
    homepage = "https://github.com/trufae/parla";
    license = lib.licenses.gpl3Only;
    mainProgram = "parla";
    maintainers = [ lib.maintainers.dotlambda ];
    platforms = lib.platforms.linux;
  };
})

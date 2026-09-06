{
  lib,
  stdenv,
  fetchurl,
  appstream,
  blueprint-compiler,
  desktop-file-utils,
  gjs,
  gst_all_1,
  libadwaita,
  meson,
  ninja,
  pkg-config,
  typescript_7,
  wrapGAppsHook4,
  gnome,
}:
stdenv.mkDerivation (finalAttrs: {
  pname = "decibels";
  version = "49.6.1";

  src = fetchurl {
    url = "mirror://gnome/sources/decibels/${lib.versions.major finalAttrs.version}/decibels-${finalAttrs.version}.tar.xz";
    hash = "sha256-mme6FN8jUXyEn8/ep2THOiQeWQVSmbEl6YrqsqeAGtU=";
  };

  patches = [
    (fetchurl {
      name = "hotfix-ts-expect-error.patch";
      url = "https://github.com/rxrbln/t2sde/raw/77c85e18a3f99567c225ddd3932379d284d43018/package/audio/decibels/hotfix-ts-expect-error.patch";
      hash = "sha256-9FNQlzFRUoAzeuzBAZzo3goLLag0e+ZXwzoGCZ9F+Wg=";
    })
    (fetchurl {
      name = "typescript6.patch";
      url = "https://github.com/rxrbln/t2sde/raw/77c85e18a3f99567c225ddd3932379d284d43018/package/audio/decibels/typescript6.patch";
      hash = "sha256-NvDEUN2uLm/IsuPo/cwZ1AB+8E4ZmI39+HE+8d9JxAM=";
    })
  ];

  nativeBuildInputs = [
    appstream
    blueprint-compiler
    desktop-file-utils
    meson
    ninja
    pkg-config
    typescript_7
    wrapGAppsHook4
  ];

  buildInputs = [
    gjs
    gst_all_1.gstreamer
    gst_all_1.gst-plugins-base # for GstVideo
    gst_all_1.gst-plugins-bad # for GstPlay
    gst_all_1.gst-plugins-good # for scaletempo
    gst_all_1.gst-libav
    libadwaita
  ];

  # NOTE: this is applied after install to ensure `tsc` doesn't
  # mess with us
  #
  # gjs uses the invocation name to add gresource files
  # to get around this, we set the entry point name manually
  preFixup = ''
    sed -i "1 a imports.package._findEffectiveEntryPointName = () => 'org.gnome.Decibels';" $out/bin/org.gnome.Decibels
  '';

  passthru = {
    updateScript = gnome.updateScript {
      packageName = "decibels";
    };
  };

  meta = {
    description = "Play audio files";
    homepage = "https://gitlab.gnome.org/GNOME/decibels";
    changelog = "https://gitlab.gnome.org/GNOME/decibels/-/blob/${finalAttrs.version}/NEWS?ref_type=tags";
    license = lib.licenses.gpl3Only;
    teams = [ lib.teams.gnome ];
    mainProgram = "org.gnome.Decibels";
    platforms = lib.platforms.linux;
  };
})

{
  lib,
  stdenv,
  fetchFromGitHub,
  gst_all_1,
  pciutils,
  pkg-config,
  meson,
  ninja,
  obs-studio,
  nix-update-script,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "obs-vaapi";
  version = "0.4.2";

  strictDeps = true;
  __structuredAttrs = true;

  src = fetchFromGitHub {
    owner = "fzwoch";
    repo = "obs-vaapi";
    tag = finalAttrs.version;
    hash = "sha256-ykiLsHL3hoe0ibxMxp4zrqeSeQfgnJfNg7Yb5i9HDJQ=";
  };

  nativeBuildInputs = [
    pkg-config
    meson
    ninja
  ];

  buildInputs = with gst_all_1; [
    gstreamer
    gst-plugins-base
    obs-studio
    pciutils
  ];

  # Fix output directory
  postInstall = ''
    mkdir $out/lib/obs-plugins
    mv $out/lib/obs-vaapi.so $out/lib/obs-plugins/
  '';

  # - We need "getLib" instead of default derivation, otherwise it brings gstreamer-bin;
  # - without gst-plugins-base it won't even show proper errors in logs;
  # - Without gst-plugins-bad it won't find element "vapostproc";
  # Tip: "could not link appsrc to videoconvert1" can mean a lot of things, enable GST_DEBUG=2 for help.
  passthru = {
    updateScript = nix-update-script { };
    obsWrapperArguments =
      let
        gstreamerHook =
          package: "--prefix GST_PLUGIN_SYSTEM_PATH_1_0 : ${lib.getLib package}/lib/gstreamer-1.0";
      in
      with gst_all_1;
      map gstreamerHook [
        gstreamer
        gst-plugins-base
        gst-plugins-bad
      ];
  };

  meta = {
    description = "OBS Studio VAAPI support via GStreamer";
    homepage = "https://github.com/fzwoch/obs-vaapi";
    changelog = "https://github.com/fzwoch/obs-vaapi/releases/tag/${finalAttrs.version}";
    maintainers = with lib.maintainers; [
      ahuzik
      pedrohlc
      mistyttm
    ];
    license = lib.licenses.gpl2Plus;
    inherit (obs-studio.meta) platforms;
  };
})

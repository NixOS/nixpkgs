{
  lib,
  buildGoModule,
  doubletake,
  fetchFromGitHub,
  makeWrapper,
  nix-update-script,
  gst_all_1,
  libheif,
  pipewire,
  pulseaudio,
  withAirPlay ? true,
}:

buildGoModule (finalAttrs: {
  pname = "cast-helper";
  version = "0.5.0";

  __structuredAttrs = true;

  src = fetchFromGitHub {
    owner = "Conava";
    repo = "cast-helper";
    tag = "v${finalAttrs.version}";
    hash = "sha256-PSCB11cmcjnR2LNi/5mTRFKbBk0MB89m4y5ul6PplG4=";
  };

  vendorHash = "sha256-JdnJBwV2DHo/1EZ5v6bxC1JK/5PUIZeRmjroMnZrQoQ=";

  env.CGO_ENABLED = "0";

  ldflags = [
    "-s"
    "-w"
  ];

  # The tests need GStreamer and a network.
  doCheck = false;

  nativeBuildInputs = [ makeWrapper ];

  # GStreamer is loaded at run time (purego), so the binary needs to find its
  # libraries and plugins, and the tools it calls, without help from the system.
  # NVIDIA's libraries come with the system's driver, so they are searched last.
  postInstall = ''
    wrapProgram $out/bin/cast-helper \
      --prefix LD_LIBRARY_PATH : ${
        lib.makeLibraryPath [
          gst_all_1.gstreamer
          gst_all_1.gst-plugins-base
        ]
      } \
      --suffix LD_LIBRARY_PATH : /run/opengl-driver/lib \
      --prefix GST_PLUGIN_SYSTEM_PATH_1_0 : ${
        lib.makeSearchPathOutput "lib" "lib/gstreamer-1.0" [
          gst_all_1.gstreamer
          gst_all_1.gst-plugins-base
          gst_all_1.gst-plugins-good
          gst_all_1.gst-plugins-bad
          gst_all_1.gst-libav
          pipewire
        ]
      } \
      --prefix PATH : ${
        lib.makeBinPath (
          [
            gst_all_1.gstreamer
            pipewire
            pulseaudio
            libheif
          ]
          ++ lib.optional withAirPlay doubletake
        )
      }
  '';

  passthru.updateScript = nix-update-script { };

  meta = {
    description = "Cast a Linux desktop to Chromecast and AirPlay devices, and media to DLNA and Sonos devices";
    homepage = "https://github.com/Conava/cast-helper";
    changelog = "https://github.com/Conava/cast-helper/releases/tag/v${finalAttrs.version}";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [ MuntasirSZN ];
    mainProgram = "cast-helper";
    platforms = lib.platforms.linux;
  };
})

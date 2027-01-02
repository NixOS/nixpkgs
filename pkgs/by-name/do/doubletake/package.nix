{
  lib,
  buildGoModule,
  fetchFromGitHub,
  installShellFiles,
  makeWrapper,
  nix-update-script,
  pkg-config,
  fdk_aac,
  gst_all_1,
  libpulseaudio,
  pipewire,
  pulseaudio,
  xrandr,
}:

buildGoModule (finalAttrs: {
  pname = "doubletake";
  version = "0.7.0";

  __structuredAttrs = true;

  src = fetchFromGitHub {
    owner = "omarroth";
    repo = "doubletake";
    tag = "v${finalAttrs.version}";
    hash = "sha256-X2fQQxiel4IYOGaRNG0cS6XwXAzZkJ72tu0q6hlHVhU=";
  };

  vendorHash = "sha256-XOUpy/2uNOSMgAmxc7ZcjXWKn90Owswm+buAoZSaE54=";

  nativeBuildInputs = [
    pkg-config
    installShellFiles
    makeWrapper
  ];

  buildInputs = [
    gst_all_1.gstreamer
    gst_all_1.gst-plugins-base
    fdk_aac
  ];

  subPackages = [ "cmd/doubletake" ];

  tags = [ "fdk_aac" ];
  env.CGO_ENABLED = "1";

  ldflags = [
    "-s"
    "-w"
    "-X doubletake/internal/version.Version=${finalAttrs.version}"
    "-X doubletake/internal/version.Commit=${finalAttrs.src.tag}"
  ];

  # Tests need GStreamer plugins, a sound server and local sockets.
  doCheck = false;

  postInstall = ''
    installManPage man/man1/doubletake.1
    installShellCompletion --bash --name doubletake completions/doubletake.bash

    install -Dm644 systemd/doubletake.service.in $out/lib/systemd/user/doubletake.service
    substituteInPlace $out/lib/systemd/user/doubletake.service \
      --replace-fail "@bindir@" "$out/bin"

    install -Dm644 LICENSE COPYING.GPL -t $out/share/licenses/doubletake
  '';

  # libfdk-aac is dlopen()ed by soname, GStreamer plugins are looked up at runtime.
  postFixup = ''
    wrapProgram $out/bin/doubletake \
      --prefix PATH : ${
        lib.makeBinPath [
          gst_all_1.gstreamer
          pipewire
          pulseaudio
          xrandr
        ]
      } \
      --prefix LD_LIBRARY_PATH : ${
        lib.makeLibraryPath [
          fdk_aac
          libpulseaudio
          pipewire
        ]
      } \
      --prefix GST_PLUGIN_SYSTEM_PATH_1_0 : ${
        lib.makeSearchPath "lib/gstreamer-1.0" (
          with gst_all_1;
          [
            # The default (bin) output has no plugins.
            gstreamer.out
            gst-plugins-base
            gst-plugins-good
            gst-plugins-bad
            gst-plugins-ugly
            gst-libav
          ]
          ++ [ pipewire ]
        )
      }
  '';

  passthru.updateScript = nix-update-script { };

  meta = {
    description = "AirPlay sender: mirror a desktop and audio to Apple TV and other AirPlay receivers";
    homepage = "https://github.com/omarroth/doubletake";
    changelog = "https://github.com/omarroth/doubletake/releases/tag/v${finalAttrs.version}";
    license = lib.licenses.lgpl3Plus;
    maintainers = with lib.maintainers; [ MuntasirSZN ];
    mainProgram = "doubletake";
    platforms = lib.platforms.linux;
  };
})

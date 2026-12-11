{
  lib,
  rustPlatform,
  fetchFromGitHub,
  pkg-config,
  gst_all_1,
}:

rustPlatform.buildRustPackage (finalAttrs: {
  pname = "tauri-asset-gst-plugin";
<<<<<<< HEAD
<<<<<<< HEAD
  version = "0.0.1";
=======
<<<<<<< HEAD
  version = "0.0.1";
=======
  version = "0.0.2";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
  version = "0.0.2";
=======
  version = "0.0.1";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)

  __structuredAttrs = true;

  src = fetchFromGitHub {
    owner = "tauri-apps";
    repo = "tauri-gstreamer-plugin";
    tag = "gst-plugin-tauri-v${finalAttrs.version}";
<<<<<<< HEAD
<<<<<<< HEAD
=======
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
<<<<<<< HEAD
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
    hash = "sha256-bn2CnMRIjgLytO0bHMoKnU/gnqfF8ye8fZPrRHibjwE=";
  };

  cargoHash = "sha256-b0RcECJglSrjPe1FdSVUviaHIpoo89RkKRGXjLKAWJE=";
<<<<<<< HEAD
=======
=======
=======
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
    hash = "sha256-KgPRNncPrszHiT5jjKlWWcGRp3YQ3RH2DwYI5wfgflg=";
  };

  cargoHash = "sha256-TIfNIyL3hISx++sO+fqdnJKTPXnNiEr7SA0eZ4HDN10=";
<<<<<<< HEAD
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
=======
    hash = "sha256-bn2CnMRIjgLytO0bHMoKnU/gnqfF8ye8fZPrRHibjwE=";
  };

  cargoHash = "sha256-b0RcECJglSrjPe1FdSVUviaHIpoo89RkKRGXjLKAWJE=";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)

  nativeBuildInputs = [
    pkg-config
  ];

  buildInputs = [
    gst_all_1.gstreamer
    gst_all_1.gst-plugins-base
  ];

  postInstall = ''
    mkdir $out/lib/gstreamer-1.0
    mv $out/lib/*.so $out/lib/gstreamer-1.0/
  '';

  meta = {
    description = "GStreamer plugin to support media playback via Tauri's asset:// protocol";
    homepage = "https://github.com/tauri-apps/tauri-gstreamer-plugin/";
    license = [
      lib.licenses.mit
      lib.licenses.asl20
    ];
    maintainers = with lib.maintainers; [ snu ];
    platforms = lib.platforms.linux;
  };
})

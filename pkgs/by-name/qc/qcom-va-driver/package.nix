{
  lib,
  stdenv,
  fetchFromGitHub,
  meson,
  ninja,
  pkg-config,
  glslang,
  libva,
  libdrm,
  libglvnd,
  libgbm,
  vulkan-headers,
  vulkan-loader,
  ffmpeg-headless,
  gst_all_1,
  nix-update-script,
  withHardwareTests ? false,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "qcom-va-driver";
  version = "1.2.0";

  src = fetchFromGitHub {
    owner = "radxa-pkg";
    repo = "qcom-va-driver";
    tag = "v${finalAttrs.version}";
    hash = "sha256-wIDy3Jd/9KNZWit1QMeVOqt0cGK+0uizjT+O3P+XUEU=";
  };

  __structuredAttrs = true;
  strictDeps = true;

  nativeBuildInputs = [
    meson
    ninja
    pkg-config
    glslang
  ];

  buildInputs = [
    libva
    libdrm
    libglvnd
    libgbm
    vulkan-headers
    vulkan-loader
  ]
  ++ lib.optionals withHardwareTests [
    ffmpeg-headless
    gst_all_1.gst-plugins-base
  ];

  mesonFlags = [
    "-Dgpu_copy=enabled"
    "-Dcdsp_vpp=disabled"
    "-Dvulkan_vpp=enabled"
    "-Dtests=${lib.boolToString withHardwareTests}"
  ];

  doCheck = true;

  passthru.updateScript = nix-update-script { };

  meta = {
    description = "VA-API driver for Qualcomm Iris video hardware";
    homepage = "https://github.com/radxa-pkg/qcom-va-driver";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [ dmfrpro ];
    platforms = [ "aarch64-linux" ];
  };
})

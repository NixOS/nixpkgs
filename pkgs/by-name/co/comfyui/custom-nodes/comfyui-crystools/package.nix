{
  lib,
  stdenv,
  buildComfyUICustomNode,
  fetchFromGitHub,
  fetchpatch,
}:

buildComfyUICustomNode (finalAttrs: {
  pname = "comfyui-crystools";
  version = "1.26.0";

  src = fetchFromGitHub {
    owner = "crystian";
    repo = "ComfyUI-Crystools";
    tag = finalAttrs.version;
    hash = "sha256-YMDt9+QXF7QpCajwRXYx6GEJDdRXFOo2fnQXUqNviVE=";
  };

  installName = "ComfyUI-Crystools";

  # Crystools 1.26.0 targets the old ComfyUI menu and requests its CSS from a
  # lowercase extension path.  Backport the upstream fixes; drop these patches
  # when 1.27.4 is released and the package is bumped.
  patches = [
    (fetchpatch {
      name = "comfyui-crystools-new-ui.patch";
      url = "https://github.com/crystian/ComfyUI-Crystools/commit/2f18256c5b5063937106f29a8e0a7db3ae3869b7.patch";
      hash = "sha256-HqOZomqjkvlGnUGm2CK0BTXBZX9r4D41A91LrPcQuXM=";
      includes = [
        "web/monitor.css"
        "web/monitorUI.js"
      ];
    })
    (fetchpatch {
      name = "comfyui-crystools-capitalized-css-path.patch";
      url = "https://github.com/crystian/ComfyUI-Crystools/commit/c78eab182c5d5dd07ea394d76f3c1957ef427672.patch";
      hash = "sha256-dUz7K/q6ZxUgCCFxdq22Iiedz8MXmubyR9ShGBOKGA4=";
      includes = [ "web/styles.js" ];
    })
  ];

  # ComfyUI already provides these, but list them explicitly so a dependency
  # change cannot silently break Crystools.
  pythonDeps =
    ps:
    with ps;
    [
      deepdiff
      numpy
      piexif
      pillow
      psutil
      py-cpuinfo
      torch
    ]
    ++ lib.optionals (!stdenv.hostPlatform.isAarch64) [ pynvml ];

  meta = {
    description = "Resource monitor, progress bar, metadata tools and debugging nodes for ComfyUI";
    homepage = "https://github.com/crystian/ComfyUI-Crystools";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [ knightfemale ];
    platforms = lib.platforms.linux ++ lib.platforms.darwin;
  };
})

{
  lib,
  stdenv,
  runCommand,
  vulkan-tools,
  weston,
  xvfb-run,
}:

# Upstream's mock driver reports a fake GPU, so the tools can run without one.
runCommand "vulkan-tools-test-mock-driver"
  {
    nativeBuildInputs = [
      vulkan-tools
    ]
    ++ lib.optionals stdenv.hostPlatform.isLinux [
      weston
      xvfb-run
    ];
    env.VK_DRIVER_FILES = "${vulkan-tools.mock}/share/vulkan/icd.d/VkICD_mock_icd.json";
  }
  (
    ''
      vulkaninfo --summary | grep "Vulkan Mock Device"
    ''
    + lib.optionalString stdenv.hostPlatform.isLinux ''
      for cube in vkcube vkcubepp; do
        for wsi in xcb xlib; do
          xvfb-run -a $cube --wsi $wsi --c 20
        done
      done

      export XDG_RUNTIME_DIR=$(mktemp -d)
      # weston succeeds even if its program fails, hence the marker file.
      weston --backend=headless -- bash -ec '
        for cube in vkcube vkcubepp; do
          $cube --wsi wayland --c 20
        done
        touch wayland-passed
      '
      test -e wayland-passed
    ''
    + ''
      touch $out
    ''
  )

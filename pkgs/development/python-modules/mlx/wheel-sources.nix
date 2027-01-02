{
  version = "0.32.5";
  # Hash of the upstream source used for examples and benchmarks matching the wheel version.
  testSourceHash = "sha256-ZctjMSntAeeQlmwyd8h63exfNAL0yfJOSNqdtb/bC3Y=";

  mlx = {
    "3.13-aarch64-darwin" = {
      platform = "macosx_14_0_arm64";
      dist = "cp313";
      hash = "sha256-Tgc+ilZou5V9vugqVx58g3m8118KJKmGIo1mGrkLzQU=";
    };
    "3.14-aarch64-darwin" = {
      platform = "macosx_14_0_arm64";
      dist = "cp314";
      hash = "sha256-T7737aKfVojn3xI3jr9cFCjUAonYNI+Tq/Sbvurfy9k=";
    };
  };

  mlx-metal = {
    "14" = {
      platform = "macosx_14_0_arm64";
      hash = "sha256-xmLDVDucXaLL4SEmnN8JnRREekjawtTT6Wll3zYpx4c=";
    };
    "15" = {
      platform = "macosx_15_0_arm64";
      hash = "sha256-TRgDCD0dBAkuuw/bweIEu8bEwd3ONzKiQJsz/zsE4mw=";
    };
    # Includes NAX kernels for supported GPUs running macOS 26.2 or newer.
    "26" = {
      platform = "macosx_26_0_arm64";
      hash = "sha256-tjZXyGvNzmNFNnF7JBVGTae5RO8JE0y5bpCz3IrQQ+s=";
    };
  };
}

{ mkTdarr, ccextractor }:

mkTdarr {
  pname = "tdarr-node";
  component = "node";

  hashes = {
    linux_x64 = "sha256-pgsW0ynmXJhzAEW8/F/FGizDsDti4iVRkPpWFw+78CM=";
    linux_arm64 = "sha256-WT8Gt0PtBPFW/gDTVYTgCtB3kSGR4agHwpayWHhT6gs=";
    darwin_arm64 = "sha256-W0hBLYhDOyD2Lps5m9/Bc7pXcdx+kvh/RGLPGuEJ3iU=";
  };

  includeInPath = [ ccextractor ];
}

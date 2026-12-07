{ mkTdarr, ccextractor }:

mkTdarr {
  pname = "tdarr-server";
  component = "server";

  hashes = {
    linux_x64 = "sha256-sb/hE7cIqIS8VUSunvtGz+qiNA1IsVCR1qPCH2tAal0=";
    linux_arm64 = "sha256-+wUcTwed4855eSktU4wZTRBfuMRszB5T28lmY2z3HYg=";
    darwin_arm64 = "sha256-xW2qVztJUe+CAihyubwEQsoEThnGau5TtTUQNIYGpCw=";
  };

  includeInPath = [ ccextractor ];
  installIcons = true;
}

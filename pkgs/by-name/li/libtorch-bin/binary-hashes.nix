version:
builtins.getAttr version {
  "2.9.1" = {
    aarch64-darwin-cpu = {
      name = "libtorch-macos-arm64-2.9.1.zip";
      url = "https://download.pytorch.org/libtorch/cpu/libtorch-macos-arm64-2.9.1.zip";
      hash = "sha256-qcoId3GU8oIMhFryRgQDCWvQGchg+pFArnfPcce6voc=";
    };
    x86_64-linux-cpu = {
      name = "libtorch-shared-with-deps-2.9.1-cpu.zip";
      url = "https://download.pytorch.org/libtorch/cpu/libtorch-shared-with-deps-2.9.1%2Bcpu.zip";
      hash = "sha256-BZnDdUZ/lYteHJFc2TykfdVkPwo5VhGebz+bOAGiSnA=";
    };
    x86_64-linux-cuda = {
      name = "libtorch-shared-with-deps-2.9.1-cu130.zip";
      url = "https://download.pytorch.org/libtorch/cu130/libtorch-shared-with-deps-2.9.1%2Bcu130.zip";
      hash = "sha256-PtjzeqJAdcew3ck5mtbOUF/ZmQU+eWqQr1AeGFsK6lk=";
    };
  };
}

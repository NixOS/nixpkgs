{ fetchurl }:
rec {
  version = "1.8.17";
  src = fetchurl {
    url = "https://www.openafs.org/dl/openafs/${version}/openafs-${version}-src.tar.bz2";
    hash = "sha256-E15AZOhONSZyF7tQTS1OcFVBM0gpTBAMj9cshXKSAlk=";
  };

  srcs = [
    src
    (fetchurl {
      url = "https://www.openafs.org/dl/openafs/${version}/openafs-${version}-doc.tar.bz2";
      hash = "sha256-U4u8KrMMErpI/Y0qRaQNHJE1AAPFviiGLfTt75Mvrmw=";
    })
  ];
}

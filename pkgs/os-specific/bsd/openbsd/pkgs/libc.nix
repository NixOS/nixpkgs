{
  lib,
  stdenvNoLibc,
  symlinkJoin,
  libcMinimal,
  librthread,
  libm,
  librpcsvc,
  libutil,
  libexecinfo,
  libkvm,
  rtld,
  version,
}:

symlinkJoin {
  pname = "libc-openbsd";
  inherit version;

  outputs = [
    "out"
    "dev"
    "man"
  ];

  paths =
    lib.concatMap
      (p: [
        (lib.getDev p)
        (lib.getLib p)
        (lib.getMan p)
      ])
      (
        [
          libcMinimal
          libm
          librthread
          librpcsvc
          libutil
          libexecinfo
          libkvm
        ]
        ++ (lib.optional (!stdenvNoLibc.hostPlatform.isStatic) rtld)
      );

  postBuild = ''
    rm -r "$out/nix-support"
    fixupPhase
  '';

  meta = {
    description = "OpenBSD C library and runtime support libraries";
    inherit (libcMinimal.meta) maintainers platforms;
  };
}

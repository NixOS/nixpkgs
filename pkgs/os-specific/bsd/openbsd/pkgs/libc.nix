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

let
  libraries = [
    libcMinimal
    libm
    librthread
    librpcsvc
    libutil
    libexecinfo
    libkvm
  ]
  ++ (lib.optional (!stdenvNoLibc.hostPlatform.isStatic) rtld);
in
symlinkJoin {
  pname = "libc-openbsd";
  inherit version;

  outputs = [
    "out"
    "dev"
    "man"
  ];

  paths = lib.concatMap (p: [
    (lib.getDev p)
    (lib.getLib p)
    (lib.getMan p)
  ]) libraries;

  postBuild = ''
    rm -r "$out/nix-support"
    fixupPhase
  '';

  meta = {
    description = "OpenBSD C library and runtime support libraries";
    license = lib.licenses.AND (map (p: p.meta.license) libraries);
    inherit (libcMinimal.meta) maintainers platforms;
  };
}

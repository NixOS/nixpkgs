{
  lib,
  fetchpatch2,
  stdenv,
  windows,
  autoreconfHook,
  mingw_w64_headers,
  crt ? stdenv.hostPlatform.libc,
}:

stdenv.mkDerivation {
  pname = "mingw-w64";
  inherit (mingw_w64_headers) version src meta;

  patches = [
    # Backport support for ARM64X on aarch64-w64-mingw.
    (fetchpatch2 {
      url = "https://github.com/mingw-w64/mingw-w64/commit/86da9a00d2bd0b45b57f6dc278638771a2ee7586.patch?full_index=1";
      hash = "sha256-X6AVr5s8IkLX4rk2zwZPNSdHakW2fEB7RZNaz9JvMbk=";
    })
    (fetchpatch2 {
      url = "https://github.com/mingw-w64/mingw-w64/commit/4363da82f4ae53341c19c80deef80f84e7b19d79.patch?full_index=1";
      hash = "sha256-EHh76UN0JNMB2zCpF3b6TZT4kGRcAN+3ThpsVZXEkhs=";
    })
    (fetchpatch2 {
      url = "https://github.com/mingw-w64/mingw-w64/commit/901eef48e306bc69d9687f3aa3c0629da967a788.patch?full_index=1";
      hash = "sha256-/IdqJkM9hKBXqnq8h34AjJuLQSOr8PMl0bO/EBr+CQ4=";
    })
  ];

  outputs = [
    "out"
    "dev"
  ];

  configureFlags = [
    (lib.enableFeature true "idl")
    (lib.enableFeature true "secure-api")
    (lib.withFeatureAs true "default-msvcrt" crt)

    # Including other architectures causes errors with invalid asm
    (lib.enableFeature stdenv.hostPlatform.isi686 "lib32")
    (lib.enableFeature stdenv.hostPlatform.isx86_64 "lib64")
    (lib.enableFeature stdenv.hostPlatform.isAarch64 "libarm64")
    (lib.enableFeature stdenv.hostPlatform.isEC "arm64x")
  ];

  # For some reason, stripping the archives breaks MinGW for ARM64EC, causing LLD to crash when linking them.
  dontStrip = stdenv.hostPlatform.isEC;

  # MinGW has no pthreads of its own; threading goes through the Win32 API
  # declared by these headers. See `threadModel` in
  # pkgs/development/compilers/gcc/ng/common/libgcc/default.nix.
  passthru.threadModel = "win32";

  enableParallelBuilding = true;

  nativeBuildInputs = [ autoreconfHook ];
  buildInputs = [ mingw_w64_headers ];
  hardeningDisable = [
    "stackprotector"
    "fortify"
  ];
}

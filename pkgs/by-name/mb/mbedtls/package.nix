{
  lib,
  stdenv,
  callPackage,
  fetchurl,
}:

callPackage ./generic.nix {
  version = "3.6.8";
  hash = "sha256-hbwD8EaAwsV8AyhmCKqR5IyPNt9daqAl+f0thD+63nY=";

  patches = [
    # Fixes the build with GCC 14 on aarch64.
    #
    # See:
    # * <https://github.com/openwrt/openwrt/pull/15479>
    # * <https://github.com/Mbed-TLS/mbedtls/issues/9003>
    (fetchurl {
      url = "https://raw.githubusercontent.com/openwrt/openwrt/52b6c9247997e51a97f13bb9e94749bc34e2d52e/package/libs/mbedtls/patches/100-fix-gcc14-build.patch";
      hash = "sha256-20bxGoUHkrOEungN3SamYKNgj95pM8IjbisNRh68Wlw=";
    })
  ]
  ++ lib.optionals stdenv.hostPlatform.is32bit [
    # Fixes build with GCC 15.3 on 32-bit platforms.
    # See: https://github.com/Mbed-TLS/mbedtls/pull/10793
    ./fix-gcc153-32bit.patch
  ];
}

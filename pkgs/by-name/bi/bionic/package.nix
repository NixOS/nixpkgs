{
  stdenv,
  pkgs,
  bionic-prebuilt,
}:

# TODO(@Ericson2314): Build bionic libc from source
if stdenv.hostPlatform.useAndroidPrebuilt then
  pkgs."androidndkPkgs_${stdenv.hostPlatform.androidNdkVersion}".libraries
else
  bionic-prebuilt

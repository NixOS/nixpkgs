{
  lib,
  stdenv,
  callPackage,
  ...
}@args:
let
  pname = "lmstudio-bionic";

<<<<<<< HEAD
<<<<<<< HEAD
=======
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
<<<<<<< HEAD
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
  version_aarch64-darwin = "1.2.3-7";
  hash_aarch64-darwin = "sha256-4nJtdWhM36yKJ4aYh9p2mNzStXviPQgYwlkbNMiMv6c=";
  version_x86_64-linux = "1.2.3-7";
  hash_x86_64-linux = "sha256-XQCq4LR7IVkc/DoTPRmcFAexPJ1b7bjCBB/KyqBeXU0=";
  version_aarch64-linux = "1.2.3-7";
  hash_aarch64-linux = "sha256-aJG/tjZYyxtMI2jVOTdMmAkGaFSIK3mYu+bf0yVXGmM=";
<<<<<<< HEAD
=======
=======
=======
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
  version_aarch64-darwin = "1.2.6-2";
  hash_aarch64-darwin = "sha256-YwOLh7S68fHcMCBiP5f3ByVJBbpkJnwfHsiqFHc3PU8=";
  version_x86_64-linux = "1.2.6-2";
  hash_x86_64-linux = "sha256-D5iUVftwZMm8zLXuOYo6/0pffkJHPksRMdTILcFMwfQ=";
  version_aarch64-linux = "1.2.6-2";
  hash_aarch64-linux = "sha256-JNk2HDAh2+Ot1AA74hyJ2veTjh0y9OQildZH/2A1m7o=";
<<<<<<< HEAD
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
=======
  version_aarch64-darwin = "1.2.3-7";
  hash_aarch64-darwin = "sha256-4nJtdWhM36yKJ4aYh9p2mNzStXviPQgYwlkbNMiMv6c=";
  version_x86_64-linux = "1.2.3-7";
  hash_x86_64-linux = "sha256-XQCq4LR7IVkc/DoTPRmcFAexPJ1b7bjCBB/KyqBeXU0=";
  version_aarch64-linux = "1.2.3-7";
  hash_aarch64-linux = "sha256-aJG/tjZYyxtMI2jVOTdMmAkGaFSIK3mYu+bf0yVXGmM=";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)

  meta = {
    description = "Bionic is an easy to use desktop app for experimenting with local and open-source Large Language Models (LLMs)";
    homepage = "https://lmstudio.ai/";
    license = lib.licenses.unfree;
    mainProgram = "bionic";
    maintainers = with lib.maintainers; [
      crertel
      deftdawg
    ];
    platforms = [
      "x86_64-linux"
      "aarch64-linux"
      "aarch64-darwin"
    ];
    sourceProvenance = with lib.sourceTypes; [ binaryNativeCode ];
  };
in
if stdenv.hostPlatform.system == "aarch64-darwin" then
  callPackage ./darwin.nix {
    inherit pname meta;
    passthru.updateScript = ./update.sh;
    version = version_aarch64-darwin;
    url =
      args.url
        or "https://bionic-installers.lmstudio.ai/darwin/arm64/${version_aarch64-darwin}/Bionic-${version_aarch64-darwin}-arm64.dmg";
    hash = args.hash or hash_aarch64-darwin;
  }
else if stdenv.hostPlatform.system == "aarch64-linux" then
  callPackage ./linux.nix {
    inherit pname meta;
    passthru.updateScript = ./update.sh;
    version = version_aarch64-linux;
    url =
      args.url
        or "https://bionic-installers.lmstudio.ai/linux/arm64/${version_aarch64-linux}/Bionic-${version_aarch64-linux}-arm64.AppImage";
    hash = args.hash or hash_aarch64-linux;
  }
else
  callPackage ./linux.nix {
    inherit pname meta;
    passthru.updateScript = ./update.sh;
    version = version_x86_64-linux;
    url =
      args.url
        or "https://bionic-installers.lmstudio.ai/linux/x64/${version_x86_64-linux}/Bionic-${version_x86_64-linux}-x64.AppImage";
    hash = args.hash or hash_x86_64-linux;
  }

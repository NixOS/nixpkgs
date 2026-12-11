{
  lib,
  stdenv,
  callPackage,
  ...
}@args:
let
  pname = "lmstudio";

<<<<<<< HEAD
<<<<<<< HEAD
=======
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
<<<<<<< HEAD
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
  version_aarch64-linux = "0.4.30-2";
  hash_aarch64-linux = "sha256-Da+WGKYlNbVf0wERYYsriKDzZUTlfJj6+Gqe8gNQ48A=";
  version_aarch64-darwin = "0.4.30-2";
  hash_aarch64-darwin = "sha256-AUaZNvzTkxlsG4qDss9bIgtPZowOXuj8mfWgLPN85mY=";
  version_x86_64-linux = "0.4.30-2";
  hash_x86_64-linux = "sha256-MI10eQ07RB6KMCnpbGmT9EMJ2jzDVLPw5G7pwQovSUQ=";
<<<<<<< HEAD
=======
=======
=======
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
  version_aarch64-linux = "0.4.31-1";
  hash_aarch64-linux = "sha256-NNUOIYQxnMUL7tgU12kIouk2AEg8ptKEYU7nNHMfaGQ=";
  version_aarch64-darwin = "0.4.31-1";
  hash_aarch64-darwin = "sha256-YFpFRj7sE8Eimy7ARPSgn4qfCw1P0lBpMgfOuafCw80=";
  version_x86_64-linux = "0.4.31-1";
  hash_x86_64-linux = "sha256-Dov7eO1sDRkP/rhXQR0Jr4Bm8ofZHP8EN8hrdBqUbvs=";
<<<<<<< HEAD
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
=======
  version_aarch64-linux = "0.4.30-2";
  hash_aarch64-linux = "sha256-Da+WGKYlNbVf0wERYYsriKDzZUTlfJj6+Gqe8gNQ48A=";
  version_aarch64-darwin = "0.4.30-2";
  hash_aarch64-darwin = "sha256-AUaZNvzTkxlsG4qDss9bIgtPZowOXuj8mfWgLPN85mY=";
  version_x86_64-linux = "0.4.30-2";
  hash_x86_64-linux = "sha256-MI10eQ07RB6KMCnpbGmT9EMJ2jzDVLPw5G7pwQovSUQ=";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)

  meta = {
    description = "LM Studio is an easy to use desktop app for experimenting with local and open-source Large Language Models (LLMs)";
    homepage = "https://lmstudio.ai/";
    license = lib.licenses.unfree;
    mainProgram = "lm-studio";
    maintainers = with lib.maintainers; [ crertel ];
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
        or "https://installers.lmstudio.ai/darwin/arm64/${version_aarch64-darwin}/LM-Studio-${version_aarch64-darwin}-arm64.dmg";
    hash = args.hash or hash_aarch64-darwin;
  }
else if stdenv.hostPlatform.system == "aarch64-linux" then
  callPackage ./linux.nix {
    inherit pname meta;
    passthru.updateScript = ./update.sh;
    version = version_aarch64-linux;
    url =
      args.url
        or "https://installers.lmstudio.ai/linux/arm64/${version_aarch64-linux}/LM-Studio-${version_aarch64-linux}-arm64.AppImage";
    hash = args.hash or hash_aarch64-linux;
  }
else
  callPackage ./linux.nix {
    inherit pname meta;
    passthru.updateScript = ./update.sh;
    version = version_x86_64-linux;
    url =
      args.url
        or "https://installers.lmstudio.ai/linux/x64/${version_x86_64-linux}/LM-Studio-${version_x86_64-linux}-x64.AppImage";
    hash = args.hash or hash_x86_64-linux;
  }

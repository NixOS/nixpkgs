{
  lib,
  stdenvNoCC,
  fetchurl,
  writeShellApplication,
  cacert,
  curl,
  openssl,
<<<<<<< HEAD
<<<<<<< HEAD
  undmg,
=======
<<<<<<< HEAD
  undmg,
=======
  _7zz,
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
  _7zz,
=======
  undmg,
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
}:

stdenvNoCC.mkDerivation (finalAttrs: {
  pname = "raycast";
<<<<<<< HEAD
<<<<<<< HEAD
  version = "2.10.1.0";
=======
<<<<<<< HEAD
  version = "2.10.1.0";
=======
  version = "2.16.2.0";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
  version = "2.16.2.0";
=======
  version = "2.10.1.0";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)

  __structuredAttrs = true;
  strictDeps = true;

  src = fetchurl {
    name = "Raycast.dmg";
<<<<<<< HEAD
<<<<<<< HEAD
    url = "https://x-r2.raycast-releases.com/Raycast_2.10.1.0_563d899ebb_arm64.dmg";
    hash = "sha256-tjTPKzF/FmcreBZzSV3XkLKVMAlRKd9Qkbumw8e9u/0=";
=======
<<<<<<< HEAD
    url = "https://x-r2.raycast-releases.com/Raycast_2.10.1.0_563d899ebb_arm64.dmg";
    hash = "sha256-tjTPKzF/FmcreBZzSV3XkLKVMAlRKd9Qkbumw8e9u/0=";
=======
    url = "https://x-r2.raycast-releases.com/Raycast_2.16.2.0_b0cd0e289c_arm64.dmg";
    hash = "sha256-cI/bn/9Aj51puzta+9HPc3i195uplwHoZDKMVSC07kg=";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
    url = "https://x-r2.raycast-releases.com/Raycast_2.16.2.0_b0cd0e289c_arm64.dmg";
    hash = "sha256-cI/bn/9Aj51puzta+9HPc3i195uplwHoZDKMVSC07kg=";
=======
    url = "https://x-r2.raycast-releases.com/Raycast_2.10.1.0_563d899ebb_arm64.dmg";
    hash = "sha256-tjTPKzF/FmcreBZzSV3XkLKVMAlRKd9Qkbumw8e9u/0=";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
  };

  dontPatch = true;
  dontConfigure = true;
  dontBuild = true;
  dontFixup = true;

<<<<<<< HEAD
<<<<<<< HEAD
  nativeBuildInputs = [ undmg ];
=======
<<<<<<< HEAD
  nativeBuildInputs = [ undmg ];
=======
  # dmg is APFS formatted, which is unsupported by undmg.
  nativeBuildInputs = [ _7zz ];
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
  # dmg is APFS formatted, which is unsupported by undmg.
  nativeBuildInputs = [ _7zz ];
=======
  nativeBuildInputs = [ undmg ];
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)

  sourceRoot = "Raycast.app";

  installPhase = ''
    runHook preInstall

    mkdir -p "$out/Applications/Raycast.app"
    cp -R . "$out/Applications/Raycast.app"
    mkdir -p "$out/bin"
    ln -s "$out/Applications/Raycast.app/Contents/MacOS/Raycast" "$out/bin/raycast"

    runHook postInstall
  '';

  passthru.updateScript = lib.getExe (writeShellApplication {
    name = "raycast-update-script";
    runtimeInputs = [
      cacert
      curl
      openssl
    ];
    text = ''
      download_url="https://x.raycast-releases.com/download?platform=macos&architecture=arm64"
      url=$(curl --fail --silent --show-error --head --output /dev/null --write-out '%{redirect_url}' "$download_url")
      filename="''${url##*/}"
      version="''${filename#Raycast_}"
      version="''${version%%_*}"
      hash="sha256-$(curl --fail --silent --show-error --location "$url" | openssl dgst -sha256 -binary | openssl base64)"

      sed -i -E \
        -e 's|(version = )"[0-9]+\.[0-9]+\.[0-9]+\.[0-9]+";|\1"'"$version"'";|' \
        -e 's|url = "https://x-r2\.raycast-releases\.com/Raycast_[^"]*_arm64\.dmg";|url = "'"$url"'";|' \
        -e 's|(hash = )"sha256-[A-Za-z0-9+/]+=";|\1"'"$hash"'";|' \
        ./pkgs/by-name/ra/raycast/package.nix
    '';
  });

  meta = {
    description = "Control your tools with a few keystrokes";
    homepage = "https://www.raycast.com";
    changelog = "https://www.raycast.com/changelog/macos/${
      lib.replaceString "." "-" (lib.versions.majorMinor finalAttrs.version)
    }";
    license = lib.licenses.unfree;
    mainProgram = "raycast";
    maintainers = with lib.maintainers; [
      lovesegfault
      nyakase
      stepbrobd
      _4evy
    ];
    platforms = [
      "aarch64-darwin"
    ];
    sourceProvenance = with lib.sourceTypes; [ binaryNativeCode ];
  };
})

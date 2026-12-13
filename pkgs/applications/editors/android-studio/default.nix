{
  callPackage,
  lib,
  makeFontsConf,
  buildFHSEnv,
  stdenv,
  tiling_wm ? false,
}:

let
  mkStudio =
    opts:
    let
      inherit (opts) channel pname;
      meta = {
        description = "Official IDE for Android (${channel} channel)";
        longDescription = ''
          Android Studio is the official IDE for Android app development, based on
          IntelliJ IDEA.
        '';
        homepage =
          if channel == "stable" then
            "https://developer.android.com/studio/index.html"
          else
            "https://developer.android.com/studio/preview/index.html";
        license = with lib.licenses; [
          asl20
          unfree
        ]; # The code is under Apache-2.0, but:
        # If one selects Help -> Licenses in Android Studio, the dialog shows the following:
        # "Android Studio includes proprietary code subject to separate license,
        # including JetBrains CLion(R) (www.jetbrains.com/clion) and IntelliJ(R)
        # IDEA Community Edition (www.jetbrains.com/idea)."
        # Also: For actual development the Android SDK is required and the Google
        # binaries are also distributed as proprietary software (unlike the
        # source-code itself).
        platforms = [
          "x86_64-linux"
          "aarch64-darwin"
        ];
        maintainers =
          rec {
            stable = with lib.maintainers; [
              alapshin
            ];
            beta = stable;
            canary = stable;
            dev = stable;
          }
          ."${channel}";
        teams =
          rec {
            stable = with lib.teams; [
              android
            ];
            beta = stable;
            canary = stable;
            dev = stable;
          }
          ."${channel}";
        mainProgram = pname;
        sourceProvenance = [ lib.sourceTypes.binaryNativeCode ];
      };
      builder = if stdenv.hostPlatform.isDarwin then ./darwin.nix else ./linux.nix;
    in
    callPackage (import builder (opts // { inherit meta; })) (
      if stdenv.hostPlatform.isDarwin then
        { }
      else
        {
          inherit buildFHSEnv tiling_wm;
          fontsConf = makeFontsConf {
            fontDirectories = [ ];
          };
        }
    );
  stableVersion = {
    version = "2026.2.2.11"; # "Android Studio Rabbit 2 | 2026.2.2 Patch 3"
    sources = {
      x86_64-linux = {
        sha256Hash = "sha256-HHzPbbsKxjduOxXlNglvGHhiG0tVhtgeIlEM2DXxQ40=";
        url = "https://edgedl.me.gvt1.com/android/studio/ide-zips/2026.2.2.11/android-studio-rabbit2-patch3-linux.tar.gz";
      };
      aarch64-darwin = {
        sha256Hash = "sha256-bsvKM6VsWvCRbdry6M/Jqsn9KP2uMOx8X1rQGUS3OVY=";
        url = "https://edgedl.me.gvt1.com/android/studio/install/2026.2.2.11/android-studio-rabbit2-patch3-mac_arm.dmg";
      };
    };
  };
  betaVersion = {
    version = "2026.2.3.5"; # "Android Studio Rabbit 3 | 2026.2.3 RC 2"
    sources = {
      x86_64-linux = {
        sha256Hash = "sha256-dT2pCxfDny6QYmBbbdnPyM6XFy2yk9KLjEtxFEt2PwE=";
        url = "https://edgedl.me.gvt1.com/android/studio/ide-zips/2026.2.3.5/android-studio-rabbit3-rc2-linux.tar.gz";
      };
      aarch64-darwin = {
        sha256Hash = "sha256-mMlbvKvTPRYBdHdTFL7My3u+YMlk54u78WRQvWEmWSQ=";
        url = "https://edgedl.me.gvt1.com/android/studio/install/2026.2.3.5/android-studio-rabbit3-rc2-mac_arm.dmg";
      };
    };
  };
  latestVersion = {
    version = "2026.3.1.5"; # "Android Studio Stingray 1 | 2026.3.1 Canary 5"
    sources = {
      x86_64-linux = {
        sha256Hash = "sha256-3cvTbU4yWIwLIENnKMvcquxtaZGZ3QfqUzWKzhW62hs=";
        url = "https://edgedl.me.gvt1.com/android/studio/ide-zips/2026.3.1.5/android-studio-stingray1-canary5-linux.tar.gz";
      };
      aarch64-darwin = {
        sha256Hash = "sha256-Pvwaa96lQAoUSDZu9fbQVuuIxn4wmWHrWuvWo8jOZbM=";
        url = "https://edgedl.me.gvt1.com/android/studio/install/2026.3.1.5/android-studio-stingray1-canary5-mac_arm.dmg";
      };
    };
  };
in
{
  # Attributes are named by their corresponding release channels

  stable = mkStudio (
    stableVersion
    // {
      channel = "stable";
      pname = "android-studio";
    }
  );

  beta = mkStudio (
    betaVersion
    // {
      channel = "beta";
      pname = "android-studio-beta";
    }
  );

  dev = mkStudio (
    latestVersion
    // {
      channel = "dev";
      pname = "android-studio-dev";
    }
  );

  canary = mkStudio (
    latestVersion
    // {
      channel = "canary";
      pname = "android-studio-canary";
    }
  );
}

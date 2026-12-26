{
  buildMozillaMach,
  fetchFromGitHub,
  lib,
  fetchurl,
  git,
  nodejs,
  nss_latest,
  pkg-config,
  fetchPnpmDeps,
  pnpm_10,
  pnpmConfigHook,
  python3,
  stdenv,
}:

let
  glideVersion = "0.1.67a";
  glideRevision = "f811694f5cab";
  firefoxVersion = "162.0b5";

  firefoxSrc = fetchurl {
    url = "mirror://mozilla/firefox/releases/${firefoxVersion}/source/firefox-${firefoxVersion}.source.tar.xz";
    hash = "sha512-pnmnIIduWmxISJJFWTq9c6WErFVuNVUhHPOtHJL8SJnVH99C0AtUOXR1H7t6dqYfBqjxd6t1ZlYz99ZlmClFfw==";
  };

  patchedSrc = stdenv.mkDerivation (finalAttrs: {
    pname = "firefox-glide-browser-src-patched";
    version = glideVersion;
    GLIDE_REVISION = glideRevision;

    src = fetchFromGitHub {
      owner = "glide-browser";
      repo = "glide";
      tag = glideVersion;
      hash = "sha256-TcLAyqdImV1DQdNW9SobHGq23C9mfY6V6pBXbWiWzws=";
    };

    postUnpack = ''
      mkdir -p source/engine
      # note: the firefox tar unpacks to firefox-$version/
      tar xf ${firefoxSrc} --strip-components=1 -C source/engine
    '';

    nativeBuildInputs = [
      git
      nodejs
      python3
      pkg-config
      pnpm_10
      pnpmConfigHook
    ];

    pnpmDeps = fetchPnpmDeps {
      inherit (finalAttrs) pname version src;
      pnpm = pnpm_10;
      fetcherVersion = 5;
      hash = "sha256-DcLz8pBZjDBAJynuJO7LPiCyRb7hd4GvfWKFyCOfALM=";
    };

    buildPhase = ''
      runHook preBuild

      # replace dprint with a no-op script as it's just used for formatting a
      # generated .d.ts file, which is not worth adding it as a dependency for
      rm node_modules/.bin/dprint
      echo '#!/bin/sh' > node_modules/.bin/dprint
      chmod +x node_modules/.bin/dprint

      patchShebangs scripts/

      pnpm bootstrap --offline
      # bootstrap includes a default mozconfig but that can mess with options that `buildMozillaMach` sets, so just remove it.
      rm engine/mozconfig

      runHook postBuild
    '';

    installPhase = ''
      runHook preInstall

      cp -r engine $out

      cd $out
      for i in $(find . -type l); do
        realpath=$(readlink $i)
        rm $i
        cp $realpath $i
      done

      runHook postInstall
    '';

    dontFixup = true;
  });
in
(
  (buildMozillaMach {
    pname = "glide-browser";
    version = firefoxVersion;
    packageVersion = glideVersion;
    applicationName = "Glide";
    binaryName = "glide";
    branding = "browser/branding/glide";

    src = patchedSrc;

    extraConfigureFlags = [
      "--disable-lto"
      "--with-app-basename=Glide"
    ];

    meta = {
      description = "Extensible and keyboard-focused web browser built on Firefox";
      homepage = "https://glide-browser.app/";
      downloadPage = "https://glide-browser.app/#download";
      changelog = "https://glide-browser.app/changelog#${glideVersion}";
      license = lib.licenses.mpl20;
      maintainers = with lib.maintainers; [
        RobertCraigie
        pyrox0
      ];
      platforms = lib.platforms.unix;
      mainProgram = "glide";
    };
  }).override
    {
      # Firefox 162 requires NSS >= 3.134, which isn't in nixpkgs yet.
      nss_latest =
        if lib.versionAtLeast nss_latest.version "3.134" then
          nss_latest
        else
          nss_latest.overrideAttrs {
            version = "3.134";
            src = fetchFromGitHub {
              owner = "mozilla";
              repo = "nss";
              rev = "NSS_3_134_RTM";
              hash = "sha256-xTAKUzXyPcuLiDZxIixd0/WOaH785MAS6CaypZonM08=";
            };
          };

      enableAddonSigning = false;
      enableAddonSideload = true;
      enablePGO = false;
      enableCrashReporter = false;
      enableOfficialBranding = false;
    }
).overrideAttrs
  (prev: {
    env =
      prev.env
      // {
        GLIDE_FIREFOX_VERSION = firefoxVersion;
        MOZ_USER_DIR = "Glide Browser";
      }
      // lib.optionalAttrs stdenv.hostPlatform.isDarwin {
        # note: might be redundant
        MOZ_MACBUNDLE_NAME = "Glide.app";
      };
  })

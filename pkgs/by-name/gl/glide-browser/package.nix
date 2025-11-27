{
  buildMozillaMach,
  fetchFromGitHub,
  lib,
  fetchurl,
  git,
  nodejs,
  pkg-config,
  fetchPnpmDeps,
  pnpm_10,
  pnpmConfigHook,
  python3,
  stdenv,
}:

let
  glideVersion = "0.1.68a";
  glideRevision = "bbb4f8631198";
  firefoxVersion = "163.0b7";

  firefoxSrc = fetchurl {
    url = "mirror://mozilla/firefox/releases/${firefoxVersion}/source/firefox-${firefoxVersion}.source.tar.xz";
    hash = "sha512-tj9s9s98RLjUD+kMonibSn1OVEVjI5jhm2yS9W6xOKBMq6gK1VLZyTrTItqIChQjC5e7kTr8if34EfrwsXHJ3w==";
  };

  patchedSrc = stdenv.mkDerivation (finalAttrs: {
    pname = "firefox-glide-browser-src-patched";
    version = glideVersion;
    GLIDE_REVISION = glideRevision;

    src = fetchFromGitHub {
      owner = "glide-browser";
      repo = "glide";
      tag = glideVersion;
      hash = "sha256-GUHjjY1ezTGIkvm4rVkjyhiHuhtuAH5JAiwCYKsUrGw=";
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
      hash = "sha256-J6zH1WsC9sViDOT80U/f+tB1lly4GTAgiuKvB7pTIMg=";
    };

    buildPhase = ''
      runHook preBuild

      # replace dprint with a no-op script as it's just used for formatting a
      # generated .d.ts file, which is not worth adding it as a dependency for
      rm node_modules/.bin/dprint
      echo '#!/bin/sh' > node_modules/.bin/dprint
      chmod +x node_modules/.bin/dprint

      patchShebangs scripts/

      # `buildMozillaMach` lowers the minimum macOS SDK version itself, and its patch conflicts with Glide's
      rm src/build/moz.configure/toolchain-configure.patch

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

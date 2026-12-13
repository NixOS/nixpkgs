{
  stdenv,
  lib,
  fetchurl,
  autoPatchelfHook,
  php,
  writeShellScript,
  curl,
  jq,
  common-updater-scripts,
}:

assert lib.assertMsg (!php.ztsSupport) "blackfire only supports non zts versions of PHP";

let
  phpMajor = lib.versions.majorMinor php.version;
  inherit (stdenv.hostPlatform) system;

  version = "2026.11.4";

  hashes = {
    "x86_64-linux" = {
      system = "amd64";
      hash = {
        "8.1" = "sha256-8h63B7okwmlBpBO+S72Lto6FOFTY/z5pJ1UDlpHPQ5w=";
        "8.2" = "sha256-zCW1FeCjdmMH/X+oJ4imUmD942jLihuVDiV2qEaPBeI=";
        "8.3" = "sha256-bDJAfNn+54ZksPlJ2rMdBkRBvjN8x2+Jht04y6L7GuI=";
        "8.4" = "sha256-/Npijwm0551PnuFCPZ/e7IcsXZelqHYq0E7SE6HLZF8=";
        "8.5" = "sha256-7HQie3dBFBQf4T4nltlZVt5207Fh473osJETXr51IUM=";
        "8.6" = "sha256-JDYFaLIccELcmf+YpjF2Hxn/ZbZgLP++3ux5lCwn2y4=";
      };
    };
    "i686-linux" = {
      system = "i386";
      hash = {
        "8.1" = "sha256-WVM9Cth5XE0oP3DMvBtmfQMtQusoRiDP7Umhil2aHVA=";
        "8.2" = "sha256-U9dl7uyW9dv16pTbPKv/tilusstzqR4GCAKy5Jm3e1I=";
        "8.3" = "sha256-+rP5jYvKoX+D1zfVqDLiK1DScgpiztVYHkyIJEkdELs=";
        "8.4" = "sha256-GnrTf9eTfRMlo5EyUcrbfUSsxxwsEJ1assmFA3LteA4=";
        "8.5" = "sha256-e/xvHNEhdmJATGfuv8RYl6COZRlh+nN9kUJ+LuPHXIM=";
        "8.6" = "sha256-6wgtT1pC0GXNGLS9ehYpMDgo4Whorr0JZeyEnCQcB1E=";
      };
    };
    "aarch64-linux" = {
      system = "arm64";
      hash = {
        "8.1" = "sha256-zFUcTGk0FnAibOywZPmGxEcNz89uGqaaWUwjD5QjenA=";
        "8.2" = "sha256-z9sPeZ9E0uoYT+BYZIqQ19BsHx3qfHsVNwDHzJ8pUoI=";
        "8.3" = "sha256-XX28qtvfWESf3EcpFLn7I4tkYEQCdaD/vH1kIzKCKqg=";
        "8.4" = "sha256-0WCjPFpq9tIc5W1NkSoSXz44dojohuJKbJUy1hri4I8=";
        "8.5" = "sha256-lwJyhI2AJjBwlwd+BVvxTBN+jSgIMjqPm/E4y0KB7Ww=";
        "8.6" = "sha256-IPrfMOWwFLp6t6qb4vZ4+LF1KZaKSuSQHK+Iu79p8Bg=";
      };
    };
    "aarch64-darwin" = {
      system = "arm64";
      hash = {
        "8.1" = "sha256-3L85esURQDAegLTWMPpTJioXJiKk5hejUQysCEqH/60=";
        "8.2" = "sha256-k1vcKQiDrnkzNYF6lzndl0LwUuko/4Al/JyJbwjUNIQ=";
        "8.3" = "sha256-F7fDJyWtmpw3X1+bM9VG4O5OHn9/FENMHlzwxic9hSk=";
        "8.4" = "sha256-igmtgzCl30wI9QN/mbUE+wL2hBA1uu6wToc6vkVTX+E=";
        "8.5" = "sha256-+QjeIXnX2svpR7mihDrp2pet1idws7HHh7S7wUgZ9to=";
        "8.6" = "sha256-laijHu4s3lV1DH9QVJckBC1wJoJbmXxIzDnlpNAu3Xg=";
      };
    };
  };

  makeSource =
    { system, phpMajor }:
    let
      isLinux = builtins.match ".+-linux" system != null;
    in
    fetchurl {
      url = "https://packages.blackfire.io/binaries/blackfire-php/${version}/blackfire-php-${
        if isLinux then "linux" else "darwin"
      }_${hashes.${system}.system}-php-${builtins.replaceStrings [ "." ] [ "" ] phpMajor}.so";
      hash =
        hashes.${system}.hash.${phpMajor}
          or (throw "php-blackfire: unsupported PHP version ${phpMajor} on ${system}");
    };
in

stdenv.mkDerivation (finalAttrs: {
  pname = "php-blackfire";
  extensionName = "blackfire";
  inherit version;

  src = makeSource {
    inherit system phpMajor;
  };

  nativeBuildInputs = lib.optionals stdenv.hostPlatform.isLinux [
    autoPatchelfHook
  ];

  sourceRoot = ".";

  dontUnpack = true;

  installPhase = ''
    runHook preInstall

    install -D ${finalAttrs.src} $out/lib/php/extensions/blackfire.so

    runHook postInstall
  '';

  passthru = {
    updateScript = writeShellScript "update-${finalAttrs.pname}" ''
      set -o errexit
      export PATH="${
        lib.makeBinPath [
          curl
          jq
          common-updater-scripts
        ]
      }"
      NEW_VERSION=$(curl --silent https://blackfire.io/api/v1/releases | jq .probe.php --raw-output)

      if [[ "${version}" = "$NEW_VERSION" ]]; then
          echo "The new version same as the old version."
          exit 0
      fi

      for source in ${lib.concatStringsSep " " (builtins.attrNames finalAttrs.passthru.updateables)}; do
        update-source-version "$UPDATE_NIX_ATTR_PATH.updateables.$source" "$NEW_VERSION" --ignore-same-version
      done
    '';

    # All sources for updating by the update script.
    updateables =
      let
        createName =
          { phpMajor, system }: "php${builtins.replaceStrings [ "." ] [ "" ] phpMajor}_${system}";

        createUpdateable =
          sourceParams:
          lib.nameValuePair (createName sourceParams) (
            finalAttrs.finalPackage.overrideAttrs (attrs: {
              src = makeSource sourceParams;
            })
          );
      in
      lib.concatMapAttrs (
        system:
        { hash, ... }:

        lib.mapAttrs' (phpMajor: _hash: createUpdateable { inherit phpMajor system; }) hash
      ) hashes;
  };

  meta = {
    description = "Blackfire Profiler PHP module";
    homepage = "https://blackfire.io/";
    license = lib.licenses.unfree;
    maintainers = with lib.maintainers; [ spk ];
    platforms = lib.attrNames (lib.filterAttrs (_: v: v.hash ? ${phpMajor}) hashes);
    sourceProvenance = with lib.sourceTypes; [ binaryNativeCode ];
  };
})

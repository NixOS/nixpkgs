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

  version = "2026.12.2";

  hashes = {
    "x86_64-linux" = {
      system = "amd64";
      hash = {
        "8.1" = "sha256-qxbjOvC995gypnYhqi2Yn+dvuSYUSyvF2M0pRasuJCU=";
        "8.2" = "sha256-6wXDoK6KQq8N0bIjAXoiHsb0kxFZNPQzBEZBr3NIB3s=";
        "8.3" = "sha256-WGbUOKTBh9ciJ/B0b6oq7k7PopkKXIpvGaZOwDdEDxM=";
        "8.4" = "sha256-osVoeV/n5UVLIvbqlnLmn4+2MEo6uUftGEB+6DejSQs=";
        "8.5" = "sha256-1DDOEa0A7AVdmbpdPr6WZXfShrXKTHJbcPRCv07KbOs=";
        "8.6" = "sha256-y7Dob7ppaxwBE/URcRWZF6vWXMnn7UA0yMIL+nujRKk=";
      };
    };
    "i686-linux" = {
      system = "i386";
      hash = {
        "8.1" = "sha256-/RLxzsV91Np75aa0aoHrY0HbARIU8p4mycSSBMqXPeY=";
        "8.2" = "sha256-3egD0LJ3i5nQRSzk9BwaICyhyyoXQJkEQq3Q1Yl/1uQ=";
        "8.3" = "sha256-0994PaVuK41iStDPDnp/Po0N0KpUQFM3jo/qN/uuBvY=";
        "8.4" = "sha256-gLFDvd+gTPnedyeWRpyqz3Bf4mrWQIESi54dygyZAXw=";
        "8.5" = "sha256-ufO9czrg8jVyOh5gzGLNHKcheK5AE8z2V+yQIUF2JEQ=";
        "8.6" = "sha256-AYEVs1A5KVEUSOW5ZQZYc9wga6QMYtapMvYABJtWwNA=";
      };
    };
    "aarch64-linux" = {
      system = "arm64";
      hash = {
        "8.1" = "sha256-cl//SCInPQZFihKD/W7LvPE4YJ3B+MvD67GO9ZriSTw=";
        "8.2" = "sha256-fyu2YCCUdA7e1x1F4P44GTNKAbzDcWzkYsMa2cELepg=";
        "8.3" = "sha256-z06Jz2ldeG9MnqKu6d6gaFjj9QfpLLs7JZA2/WO8CCM=";
        "8.4" = "sha256-caYnNGK40CODHHIhseoVMKp9hxDslnSuYx5BT2N8r+w=";
        "8.5" = "sha256-1iRwZBFtaVg8Y1SzgfnClOTd27I6GXIE2jIrqx1c2FM=";
        "8.6" = "sha256-7F7y4B8VHifMxpiSISpNgDuUS+nMFXWxaFxTbhU3x6g=";
      };
    };
    "aarch64-darwin" = {
      system = "arm64";
      hash = {
        "8.1" = "sha256-tG+jS+LVv/GqxeQfDfkJcDah8gh2y+iLH4yQIQubQ/8=";
        "8.2" = "sha256-h8LlfOigZn3g4MLylc3OIC3yfq4NER14F66qKKQnRGc=";
        "8.3" = "sha256-S5M5BDKu9X0SnwcHwJWq9iz6JlHEziw9xQiGIJYlGNk=";
        "8.4" = "sha256-LydeAFISGDgrnjFJmaQ/Wm3T7kKOSBPmaEev9PXMSQ4=";
        "8.5" = "sha256-MSrJ6AVmD4/1xngfZShc23f1kWwanwbp4KA5LmSzL5A=";
        "8.6" = "sha256-F8q/bpOXuC13uUXC6d8CMNBFrAnVgJ+CLIer1OHR7EA=";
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

  internalDeps = [ php.extensions.session ];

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

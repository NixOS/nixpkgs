{
  lib,
  stdenvNoCC,
  fetchurl,
  cacert,
  nixosTests,
  nix-update-script,
  nextcloud33Packages,
  nextcloud34Packages,
  nextcloud35Packages,
}:

let
  generic =
    {
      version,
      hash,
      eol ? false,
      extraVulnerabilities ? [ ],
      packages,
    }:
    stdenvNoCC.mkDerivation rec {
      pname = "nextcloud";
      inherit version;

      __structuredAttrs = true;
      strictDeps = true;

      src = fetchurl {
        url = "https://download.nextcloud.com/server/releases/nextcloud-${version}.tar.bz2";
        inherit hash;
      };

      installPhase = ''
        runHook preInstall

        mkdir -p $out/
        cp -R . $out/

        rm $out/resources/config/ca-bundle.crt
        ln -s ${cacert}/etc/ssl/certs/ca-no-trust-rules-bundle.crt $out/resources/config/ca-bundle.crt

        runHook postInstall
      '';

      passthru = {
        tests = nixosTests.nextcloud."nextcloud${lib.versions.major version}";
        inherit packages;
        updateScript = nix-update-script {
          extraArgs = [
            "--url=https://github.com/nextcloud/server"
            "--version-regex=^v(${lib.versions.major version}\\.[0-9]+\\.[0-9]+)$"
          ];
        };
      };

      meta = {
        changelog = "https://nextcloud.com/changelog/#${lib.replaceStrings [ "." ] [ "-" ] version}";
        description = "Sharing solution for files, calendars, contacts and more";
        homepage = "https://nextcloud.com";
        teams = [ lib.teams.nextcloud ];
        license = lib.licenses.agpl3Plus;
        platforms = lib.platforms.linux;
        knownVulnerabilities =
          extraVulnerabilities ++ (lib.optional eol "Nextcloud version ${version} is EOL");
      };
    };
in
{
  nextcloud33 = generic {
    version = "33.0.12";
    hash = "sha256-J+lk9NKw5wnLN3pl4KnuN14D+5Z1IhWlkxqmvDGLHlE=";
    packages = nextcloud33Packages;
  };

  nextcloud34 = generic {
    version = "34.0.7";
    hash = "sha256-d3Y2VR3TMYwL5bMGNXcKpMrJLRIrc+z78LcDz37GbC8=";
    packages = nextcloud34Packages;
  };

  nextcloud35 = generic {
    version = "35.0.4";
    hash = "sha256-USumGliqAz1Cwf5nJjfCbDgmt4aE4YJg8UR6VdPR1ew=";
    packages = nextcloud35Packages;
  };

}

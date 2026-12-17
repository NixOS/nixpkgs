{
  lib,
  fetchFromGitHub,
  nixosTests,
  rustPlatform,
  pkg-config,
  aws-lc,
  sqlite,
  cacert,
  fetchNextcloudApp,
}:

rustPlatform.buildRustPackage rec {
  pname = "notify_push";

  # NOTE: make sure this is compatible with all Nextcloud versions
  # in nixpkgs!
  # For that, check the `<dependencies>` section of `appinfo/info.xml`
  # in the app (https://github.com/nextcloud/notify_push/blob/main/appinfo/info.xml)
  version = "1.5.1";

  src = fetchFromGitHub {
    owner = "nextcloud";
    repo = "notify_push";
    tag = "v${version}";
    hash = "sha256-Cso6iCwwkH0lvQyFB56MnNE98Tke+xwvcKkiLE/bOdk=";
  };

  cargoHash = "sha256-3L5x7FHxkSVojDU/6MouHIDxDki+0Kul1xlxdLpT+SE=";

  nativeBuildInputs = [
    pkg-config
  ];

  buildInputs = [
    aws-lc
    sqlite
  ];

  nativeCheckInputs = [
    cacert
  ];

  buildNoDefaultFeatures = true;
  buildFeatures = [ "systemd" ];

  passthru = rec {
    app = fetchNextcloudApp {
      appName = "notify_push";
      appVersion = version;
      hash = "sha256-AgjgVXi7g838C8Ho5QBDRcE74njRZNGHPe5/LNdbLrg=";
      license = "agpl3Plus";
      homepage = "https://github.com/nextcloud/notify_push";
      url = "https://github.com/nextcloud-releases/notify_push/releases/download/v${version}/notify_push-v${version}.tar.gz";
      description = "Push update support for desktop app";
    };

    test_client = rustPlatform.buildRustPackage {
      pname = "${pname}-test_client";
      inherit src version;

      buildAndTestSubdir = "test_client";

      cargoHash = "sha256-3L5x7FHxkSVojDU/6MouHIDxDki+0Kul1xlxdLpT+SE=";

      meta = meta // {
        mainProgram = "test_client";
      };
    };
    tests =
      lib.mapAttrs' (
        k: { with-postgresql-and-redis, ... }: lib.nameValuePair k with-postgresql-and-redis
      ) (lib.filterAttrs (n: v: !lib.isBool v) nixosTests.nextcloud)
      // {
        inherit test_client;
      };
  };

  meta = {
    changelog = "https://github.com/nextcloud/notify_push/releases/tag/v${version}";
    description = "Update notifications for nextcloud clients";
    mainProgram = "notify_push";
    homepage = "https://github.com/nextcloud/notify_push";
    license = lib.licenses.agpl3Plus;
    platforms = lib.platforms.linux;
    maintainers = with lib.maintainers; [ helsinki-Jo ];
  };
}

{
  lib,
  stdenv,
  airplay-cli,
  python3Packages,
  fetchFromGitHub,
  ffmpeg-headless,
  gitMinimal,
  nixosTests,
  openssl,
  writableTmpDirAsHomeHook,
  providers ? [ ],
}:

let
  pythonPackages = python3Packages.overrideScope (
    final: prev: {
      music-assistant-frontend = final.callPackage ./frontend.nix { };

      music-assistant-models = prev.music-assistant-models.overridePythonAttrs (oldAttrs: {
        version = "1.1.264";

        src = oldAttrs.src.override {
          hash = "sha256-OGspbX9G2vHeJ7++XlTQRk3fIvl676ixlp55e07w+L8=";
        };
      });

      # Radios 2 handles client errors and retries differently.
      radios = prev.radios_0;
    }
  );

  # 6.0.0.post1 causes 10+ tests to fail with encoding errors
  # Overwriting chardet for the package set causes many rebuilds and failures in other packages,
  # but luckily nothing is propagating it, so we can get away with only overlaying it for music-assistant
  chardet = pythonPackages.chardet.overridePythonAttrs (
    { src, meta, ... }:
    let
      version = "7.7.0";
    in
    {
      inherit version;
      src = src.override {
        hash = "sha256-AwyQ5+vNMINdkJBHHq8dBa4br3TA4hpYMK9E82zrC6U=";
      };

      nativeCheckInputs = with pythonPackages; [
        pytestCheckHook
      ];

      preCheck = ''
        ln -s ${
          fetchFromGitHub {
            owner = "chardet";
            repo = "test-data";
            tag = version;
            hash = "sha256-JZjRfUb+8a1crXbCxmcT2ZzWvNt+Ln6fM0c18kUrDsY=";
          }
        } tests/data
      '';

      meta = meta // {
        license = lib.licenses.bsd0;
      };
    }
  );

  providersMeta = import ./providers.nix;
  providerPackages = providersMeta.providers;
  providerNames = lib.attrNames providerPackages;
  providerDependencies = lib.concatMap (
    provider: (providerPackages.${provider} pythonPackages)
  ) providers;
in

assert
  (lib.elem "ariacast" providers) -> throw "music-assistant: ariacast has not been packaged, yet.";

pythonPackages.buildPythonApplication (finalAttrs: {
  pname = "music-assistant";
  version = "2.11.1";
  pyproject = true;

  src = fetchFromGitHub {
    owner = "music-assistant";
    repo = "server";
    tag = finalAttrs.version;
    hash = "sha256-so0c6DNJlSKA27KbiibabHTnHbnTzruoKL+/tIF4AVU=";
  };

  patches = [
    # Look up librespot from PATH at runtime
    ./librespot.patch

    # Look up cliairplay from PATH at runtime
    ./cliairplay.patch

    # Disable interactive dependency resolution, which clashes with the immutable Python environment
    ./dont-install-deps.patch
    ./community-dependency-paths.patch

    # Fix running the built-in snapcast server
    ./builtin-snapcast-server.patch

    # Fix running the webserver pytests in our nix sandbox, which only has a loopback interface,
    # by not skipping over its loopback IPv4 address:
    #
    #     """Return all Config Entries for this core module (if any)."""
    #     ip_addresses = await get_ip_addresses()
    # >   default_publish_ip = ip_addresses[0]
    #                          ^^^^^^^^^^^^^^^
    # E   IndexError: tuple index out of range
    ./fix-webserver-tests-in-sandbox.patch

    ./test-fixtures.patch

    # As providers must be configured through the nixos module, there is no gain
    # if Music Assistant tries to enable some of them without the proper dependencies.
    ./disable-default-provider.diff
  ];

  postPatch = ''
    # Remove the aiolibdatachannel substitution after 2.11.1 as this is no longer pinned to source.
    substituteInPlace pyproject.toml \
      --replace-fail "0.0.0" "${finalAttrs.version}" \
      --replace-fail "==" ">=" \
      --replace-fail "aiolibdatachannel @ git+https://github.com/music-assistant/aiolibdatachannel@950e7f0fef33000e701bae48e4872913cebbcc9a" "aiolibdatachannel>=${pythonPackages.aiolibdatachannel.version}"

    substituteInPlace tests/providers/ytmusic/test_ytmusic.py \
      --replace-fail '        patch.object(provider, "_install_packages", AsyncMock()),' ""

    rm -rv \
      music_assistant/providers/airplay_receiver/bin/shairport-sync-* \
      music_assistant/providers/spotify/bin/librespot-*

    found_bins=$(find music_assistant/ -wholename '*/bin/*' -type f -executable -print0 | tr '\0' ' ')
    if [[ -n $found_bins ]]; then
      echo "Found binaries that should be replaced with packages built from source: $found_bins"
      exit 2
    fi

    airplay_cli_version=$(grep -oP 'CLIAIRPLAY_VERSION=v\K[0-9]+\.[0-9]+\.[0-9]+' Dockerfile)
    if [[ $airplay_cli_version != ${airplay-cli.version} ]]; then
      echo "Our airplay-cli version ${airplay-cli.version} is not matching upstream $airplay_cli_version, please update it!"
      exit 5
    fi
  '';

  build-system = with pythonPackages; [
    setuptools
  ];

  makeWrapperArgs = [
    "--prefix"
    "PATH"
    ":"
    (lib.makeBinPath [ ffmpeg-headless ])
  ];

  pythonRelaxDeps = [
    "aiosqlite"
    "cryptography"
    "gql"
    "python-slugify"
    "torch"
  ];

  pythonRemoveDeps = [
    # no runtime dependency resolution
    "uv"
  ];

  dependencies =
    with pythonPackages;
    [
      # Only packages required in pyproject.toml
      aiodns
      aiofiles
      aiohttp
      aiohttp-asyncmdnsresolver
      aiohttp-fast-zlib
      aiohttp-socks
      aiolibdatachannel
      aiosqlite
      awesomeversion
      brotli
      certifi
      chardet
      colorlog
      cryptography
      defusedxml
      getmac
      gql
      hass-client
      ifaddr
      librosa
      markdownify
      mashumaro
      meteorjson
      meteorjson-orjson
      modern-colorthief
      music-assistant-frontend
      music-assistant-models
      mutagen
      numpy
      orjson
      pillow
      podcastparser
      propcache
      pyjwt
      python-slugify
      shortuuid
      torch
      torchaudio
      unidecode
      xmltodict
      zeroconf
    ]
    ++ gql.optional-dependencies.all
    ++ pyjwt.optional-dependencies.crypto;

  optional-dependencies = with pythonPackages; {
    # Required subset of optional-dependencies in pyproject.toml
    test = [
      pytest-aiohttp
      pytest-cov-stub
      pytest-timeout
      pytest-xdist
      syrupy
    ];
  };

  nativeCheckInputs =
    with pythonPackages;
    [
      ffmpeg-headless
      gitMinimal
      openssl
      pytest9_0CheckHook
      uv
      writableTmpDirAsHomeHook
    ]
    ++ lib.concatAttrValues finalAttrs.passthru.optional-dependencies
    ++ (lib.concatMap (provider: providerPackages.${provider} pythonPackages) [
      "acoustid_lookup"
      "airplay"
      "alexa"
      "amplipi"
      "apple_music"
      "audible"
      "audiobookshelf"
      "bluesound"
      "chromecast"
      "dlna"
      "filesystem_google_drive"
      "filesystem_onedrive"
      "fully_kiosk"
      "heos"
      "jellyfin"
      "lastfm_scrobble"
      "listenbrainz_scrobble"
      "local_audio"
      "mpd"
      "musiccast"
      "opensubsonic"
      "overcast"
      "plex"
      "plex_connect"
      "profiler"
      "radiobrowser"
      "roku_media_assistant"
      "sendspin"
      "smart_fades"
      "snapcast"
      "sonic_analysis"
      "sonic_similarity"
      "sonos"
      "sonos_s1"
      "soundcloud"
      "spotify"
      "squeezelite"
      "storytel"
      "tidal"
      "vban_receiver"
      "wiim"
      "yoto"
      "ytmusic"
    ]);

  preCheck = ''
    export NUMBA_CACHE_DIR=$(mktemp -d)

    # required for smart_fades tests
    mkdir -p $HOME/.cache/torch/hub/checkpoints/
    cp ${pythonPackages.beat-this.passthru.small0Ckpt} $HOME/.cache/torch/hub/checkpoints/beat_this-small0.ckpt
  '';

  disabledTestPaths = [
    # provider is missing dependencies
    "tests/providers/bandcamp"
    "tests/providers/bbc_sounds"
    "tests/providers/deezer"
    "tests/providers/filesystem_yandex_disk"
    "tests/providers/genius_lyrics"
    "tests/providers/hue_entertainment"
    "tests/providers/ibroadcast"
    "tests/providers/lifx_entertainment"
    "tests/providers/nicovideo"
    "tests/providers/qqmusic"
    "tests/providers/samsung_wam"
    "tests/providers/siriusxm"
    "tests/providers/yandex_music"
    "tests/providers/yandex_station"
    "tests/providers/yandex_ynison"
    "tests/providers/zvuk_music"

    "tests/test_provider_manifests.py::test_music_provider_manifest_media_types_agree_with_its_code[bandcamp]"
    "tests/test_provider_manifests.py::test_music_provider_manifest_media_types_agree_with_its_code[bbc_sounds]"
    "tests/test_provider_manifests.py::test_music_provider_manifest_media_types_agree_with_its_code[deezer]"
    "tests/test_provider_manifests.py::test_music_provider_manifest_media_types_agree_with_its_code[filesystem_yandex_disk]"
    "tests/test_provider_manifests.py::test_music_provider_manifest_media_types_agree_with_its_code[ibroadcast]"
    "tests/test_provider_manifests.py::test_music_provider_manifest_media_types_agree_with_its_code[nicovideo]"
    "tests/test_provider_manifests.py::test_music_provider_manifest_media_types_agree_with_its_code[qqmusic]"
    "tests/test_provider_manifests.py::test_music_provider_manifest_media_types_agree_with_its_code[siriusxm]"
    "tests/test_provider_manifests.py::test_music_provider_manifest_media_types_agree_with_its_code[yandex_music]"
    "tests/test_provider_manifests.py::test_music_provider_manifest_media_types_agree_with_its_code[zvuk_music]"
    "tests/test_provider_manifests.py::test_provider_manifest_features_agree_with_its_code[hue_entertainment]"
    "tests/test_provider_manifests.py::test_provider_manifest_features_agree_with_its_code[lifx_entertainment]"
    "tests/test_provider_manifests.py::test_provider_manifest_features_agree_with_its_code[samsung_wam]"
    "tests/test_provider_manifests.py::test_provider_manifest_features_agree_with_its_code[yandex_station]"
    "tests/test_provider_manifests.py::test_provider_manifest_features_agree_with_its_code[yandex_ynison]"
    "tests/models/test_player_provider.py::test_no_player_provider_replaces_the_features_of_the_base_class"

    # hue_entertainment is not packaged
    "tests/controllers/config/test_setup_flows.py::test_hue_pairing_flow_retry_then_success"
    "tests/models/test_player_offered_formats.py::test_formats_of_a_samsung_wam_speaker"
    # Our patches break this test
    "tests/helpers/test_util.py::TestLoadProviderModule"
    "tests/providers/airplay/test_helpers.py::test_get_cli_binary_uses_release_asset_name"
    # These require the upstream Widevine fixture format.
    "tests/providers/apple_music/test_live_radio.py::test_only_a_refusal_is_the_stream_limit_of_the_account"
    "tests/providers/apple_music/test_live_radio.py::test_a_license_is_asked_like_apple_s_own_client"
    "tests/providers/apple_music/test_streaming.py::test_library_track_with_key_server_uses_the_widevine_path"
    "tests/providers/apple_music/test_streaming.py::test_library_track_is_licensed_under_the_purchase_adam_id"
    "tests/providers/apple_music/test_streaming.py::test_catalog_track_still_licenses_under_its_own_id"
    "tests/providers/apple_music/test_streaming.py::test_the_license_request_says_whether_the_song_is_a_library_song"
    # Upstream tests for the updater removed by dont-install-deps.patch
    "tests/providers/ytmusic/test_ytmusic.py::test_install_packages_"
    # We do not have a full git repo to work with
    "tests/scripts/test_release_workflow.py"
    # timing sensitive
    "tests/controllers/music/test_music_migrations.py::test_migrate_database_backfills_external_id_lookup"
    # AssertionError: playback loop stalled (appears to be a race)
    "tests/providers/sendspin/test_dsp_channel_alignment.py"
  ]
  ++ lib.optionals (stdenv.hostPlatform.isLinux && stdenv.hostPlatform.isAarch64) [
    # RuntimeError: failed to initialize QNNPACK
    # TODO: revisit with 2.11.0
    "tests/providers/smart_fades/test_provider.py"
  ];

  pythonImportsCheck = [ "music_assistant" ];

  passthru = {
    inherit
      pythonPackages
      providerPackages
      providerNames
      ;
    providersBuiltins = providersMeta.builtins;
    pythonPath =
      pythonPackages.makePythonPath providerDependencies
      + ":${finalAttrs.finalPackage}/${pythonPackages.python.sitePackages}";
    tests = nixosTests.music-assistant;
  };

  meta = {
    broken = stdenv.hostPlatform.isDarwin;
    changelog = "https://github.com/music-assistant/server/releases/tag/${finalAttrs.src.tag}";
    description = "Music Assistant is a music library manager for various music sources which can easily stream to a wide range of supported players";
    longDescription = ''
      Music Assistant is a free, opensource Media library manager that connects to your streaming services and a wide
      range of connected speakers. The server is the beating heart, the core of Music Assistant and must run on an
      always-on device like a Raspberry Pi, a NAS or an Intel NUC or alike.
    '';
    homepage = "https://github.com/music-assistant/server";
    license = lib.licenses.asl20;
    maintainers = with lib.maintainers; [ SuperSandro2000 ];
    mainProgram = "mass";
  };
})

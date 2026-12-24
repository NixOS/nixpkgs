{
  lib,
  stdenv,
  airplay-cli,
  python3Packages,
  fetchFromGitHub,
  ffmpeg_9-headless,
  nixosTests,
  openssl,
  replaceVars,
  writableTmpDirAsHomeHook,
  writers,
  providers ? [ ],
}:

let
  pythonPackages = python3Packages.overrideScope (
    final: prev: {
      fastmcp = final.fastmcp_4;

      fastmcp-slim = final.fastmcp-slim_4;

      music-assistant-frontend = final.callPackage ./frontend.nix { };

      music-assistant-models = prev.music-assistant-models.overridePythonAttrs (oldAttrs: {
        version = "1.1.264";

        src = oldAttrs.src.override {
          hash = "sha256-OGspbX9G2vHeJ7++XlTQRk3fIvl676ixlp55e07w+L8=";
        };
      });

      pydantic-monty = final.pydantic-monty_1;
    }
  );

  inherit (import ./providers.nix)
    builtinProviders
    providerDependencies
    providerPackages
    providersWithMissingDependencies
    ;
  providerNames = lib.attrNames providerPackages;
  providersWithDependencies = lib.unique (
    providers ++ lib.concatMap (provider: providerDependencies.${provider} or [ ]) providers
  );
  providerPackageDependencies = lib.concatMap (
    provider: (providerPackages.${provider} pythonPackages)
  ) providersWithDependencies;
in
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
    (replaceVars ./ffmpeg.patch {
      ffmpeg = lib.getExe' ffmpeg_9-headless "ffmpeg";
      ffprobe = lib.getExe' ffmpeg_9-headless "ffprobe";
    })

    # Look up librespot from PATH at runtime
    ./librespot.patch

    # Look up cliairplay from PATH at runtime
    ./cliairplay.patch

    # Disable interactive dependency resolution, which clashes with the immutable Python environment
    ./dont-install-deps.patch

    # Upstream expects the tests to be run with the version set to 0.0.0
    ./upstream-test-version.patch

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

    # As providers must be configured through the nixos module, there is no gain
    # if Music Assistant tries to enable some of them without the proper dependencies.
    ./disable-default-provider.patch
  ];

  postPatch = ''
    substituteInPlace pyproject.toml \
      --replace-fail "==" ">="

    # Let the pythonRuntimeDepsCheckHook validate the frontend version
    sed -i pyproject.toml \
      -Ee 's|"music-assistant-frontend @ https://github.com/music-assistant/frontend/releases/download/([0-9][^/]*).*",|"music-assistant-frontend==\1",|'

    # Mimic an official build to avoid scary looking warnings that the installation method is not supported.
    substituteInPlace music_assistant/helpers/build_info.py \
      --replace-fail 'Path("/app/build_info.json")' 'Path("${
        writers.writeJSON "music-assistant-build-info.json" {
          inherit (finalAttrs) version;
          commit = finalAttrs.src.rev;
          source = "nixpkgs";
        }
      }")'

    rm -rv \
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

  nativeBuildInputs = with pythonPackages; [ pyprojectVersionPatchHook ];

  build-system = with pythonPackages; [
    setuptools
  ];

  pythonRelaxDeps = [
    "aiohttp"
    "aiosqlite"
    "certifi"
    "cryptography"
    "gql"
    "numpy"
    "pillow"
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
      # 6.0.0.post1 causes 10+ tests to fail with encoding errors
      # Overwriting chardet for the package set causes many rebuilds and failures in other packages,
      # but luckily nothing is propagating it, so we can get away with only overlaying it for music-assistant
      chardet_7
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
      scipy
      shortuuid
      soundfile
      torch
      torchaudio
      unidecode
      uv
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
      openssl
      pytest9_0CheckHook
      writableTmpDirAsHomeHook
    ]
    ++ lib.concatAttrValues finalAttrs.passthru.optional-dependencies
    ++ (lib.concatMap (provider: providerPackages.${provider} pythonPackages) [
      "acoustid_lookup"
      "airplay"
      "alexa"
      "apple_music"
      "audible"
      "audiobookshelf"
      "bandcamp"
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
    "tests/providers/amplipi"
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
    # Cannot succeed, since we do not have all dependencies packaged
    "tests/models/test_player_provider.py::test_no_player_provider_replaces_the_features_of_the_base_class"
    "tests/test_provider_manifests.py"
    # Would require not setting PYTHONPATH
    "tests/controllers/community_catalog/test_dependencies.py::test_clash_with_server"
    "tests/controllers/community_catalog/test_dependencies.py::test_server_package_is_not_installed"
    "tests/controllers/community_catalog/test_dependencies.py::test_sync_removes_what_the_lock_no_longer_has"
    "tests/controllers/community_catalog/test_dependencies.py::test_version_that_needs_another_server_package_is_passed_over"
    # hue_entertainment is not packaged
    "tests/controllers/config/test_setup_flows.py::test_hue_pairing_flow_retry_then_success"
    # sounds is not packaged
    "tests/providers/stream_limits/test_stream_limits.py"
    # pyamplipi is not packaged
    "tests/controllers/config/test_playback_method_entry.py"
    "tests/controllers/streams/test_live_hls_route.py"
    "tests/models/test_player_offered_formats.py"
    "tests/models/test_player_playback_method.py"
    "tests/models/test_player_playback_quality_defaults.py"
    # Upstream expects radios 0.3.2, but nixpkgs has 2.x
    "tests/controllers/provider_proxy/test_radiobrowser.py"
    "tests/controllers/provider_proxy/test_routes.py"
    "tests/providers/radiobrowser/test_requests.py"
    # Our patches break those tests
    "tests/helpers/test_util.py::TestLoadProviderModule"
    "tests/providers/airplay/test_helpers.py::test_get_cli_binary_uses_release_asset_name"
    "tests/providers/ytmusic/test_ytmusic.py::test_install_packages"
    # We do not have a full git repo to work with
    "tests/scripts/test_dev_image.py::test_dev_app_bump"
    "tests/scripts/test_release_workflow.py"
    "tests/scripts/test_unmaintained_providers_issue.py"
    # timing sensitive and racy tests
    "tests/controllers/music/test_music_migrations.py::test_migrate_database_backfills_external_id_lookup"
    "tests/controllers/music/test_recommendations.py::test_library_row_items_thread_providers_into_underlying_query"
    "tests/controllers/players/test_attach_detach.py::test_a_removed_provider_takes_the_protocols_that_ride_on_its_own_along"
    "tests/controllers/players/test_attach_detach.py::test_remove_unavailable_is_refused_while_the_providers_find_their_devices"
    "tests/controllers/players/test_identity.py::test_protocol_is_found_by_its_id_also_when_that_is_a_legacy_id"
    "tests/controllers/players/test_player_controller.py::TestReleaseWaitForPlayMedia::test_plays_as_soon_as_the_player_reports_its_leave"
    "tests/controllers/players/test_player_controller_announcements.py::TestAnnouncementInPlace::test_a_group_command_and_an_announcement_in_place_do_not_lock_each_other_out"
    "tests/controllers/players/test_player_controller_lifecycle.py::TestGroupMemberships::test_detached_player_keeps_its_place_in_a_group"
    "tests/controllers/players/test_player_grouping.py::TestGroupAndMemberLockOrder::test_an_announcement_and_a_group_command_do_not_lock_each_other_out"
    "tests/controllers/players/test_protocol_linking.py::test_restored_player_is_recognised_by_what_its_protocols_reported"
    "tests/controllers/streams/test_audio_buffer.py::test_seekable_no_eviction_after_eof"
    "tests/controllers/webserver/test_legacy_player_ids.py::test_transfer_from_a_legacy_id_needs_access_to_its_player"
    "tests/controllers/webserver/test_legacy_player_ids.py::test_user_is_limited_to_the_player_behind_a_legacy_id"
    "tests/helpers/test_pulse_capture.py::test_crash_restart_bumps_generation"
    "tests/helpers/test_tags.py::test_async_parse_tags_reaps_hanging_process"
    "tests/providers/airplay/test_stream_session.py::test_an_apple_tv_that_misses_a_flush_or_its_start_is_added_once_more"
    "tests/providers/bluesound/test_track_by_track.py::test_a_wav_track_is_served_as_a_file"
    "tests/providers/jellyfin/test_playlists.py::test_listing_permissions_have_bounded_concurrency"
    "tests/providers/playlist_metadata/test_ai.py::test_an_unreachable_engine_is_retried_far_longer"
    "tests/providers/sendspin/test_bridge_output_config.py::test_a_save_that_does_not_switch_the_output_leaves_its_default_alone"
    "tests/providers/sendspin/test_dsp_channel_alignment.py"
    "tests/providers/sendspin/test_multi_channel.py::test_a_speaker_added_to_a_set_and_removed_again_gets_and_loses_its_group"
    "tests/scenarios/test_group_power_on.py::test_a_step_or_a_seek_on_a_group_that_does_not_play_waits_for_its_members"
    "tests/scenarios/test_group_power_on.py::test_a_user_without_access_to_the_group_of_a_member_switches_no_member_on"
    "tests/scenarios/test_grouping.py::test_a_first_member_that_plays_an_input_of_its_own_keeps_leading_the_sync_group"
    "tests/scenarios/test_grouping.py::test_a_sync_group_whose_leader_refuses_its_members_forgets_that_leader"
    "tests/scenarios/test_power_control.py::test_a_plug_switched_on_elsewhere_lets_the_startup_time_run"
  ];

  pythonImportsCheck = [ "music_assistant" ];

  passthru = {
    inherit
      builtinProviders
      providerNames
      providerDependencies
      providerPackages
      providersWithMissingDependencies
      pythonPackages
      ;
    pythonPath =
      pythonPackages.makePythonPath (finalAttrs.passthru.dependencies ++ providerPackageDependencies)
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

{
  lib,
  stdenv,
  airplay-cli,
  python3Packages,
  fetchFromGitHub,
  fetchpatch,
  ffmpeg_7-headless,
  nixosTests,
  openssl,
  replaceVars,
  writableTmpDirAsHomeHook,
  providers ? [ ],
}:

let
  pythonPackages = python3Packages.overrideScope (
    final: prev: {
      # TODO: package properly when no longer using a fork
      aiolibdatachannel = final.callPackage ./aiolibdatachannel.nix { };

      # mcp v2 breaks fastmcp-slim
      mcp = final.mcp_1;

      music-assistant-frontend = final.callPackage ./frontend.nix { };

      music-assistant-models = prev.music-assistant-models.overridePythonAttrs (oldAttrs: {
        version = "1.1.205";

        src = oldAttrs.src.override {
          hash = "sha256-4pUBsUrH4mzsOvjOMHwEkfnhMfLweb+JK/v4mAimA+0=";
        };
      });
    }
  );

  # 6.0.0.post1 causes 10+ tests to fail with encoding errors
  # Overwriting chardet for the package set causes many rebuilds and failures in other packages,
  # but luckily nothing is propagating it, so we can get away with only overlaying it for music-assistant
  chardet = pythonPackages.chardet.overridePythonAttrs (
    { src, meta, ... }:
    let
      version = "7.6.0";
    in
    {
      inherit version;
      src = src.override {
        hash = "sha256-7xloMYaoAB1uwj4/5KK8PFd/mjXTgMFjS0SGW7Rrynw=";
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
            hash = "sha256-kgD/fCxVuxgn6x2JVf4ij8ptzRi7AfqswccQ0akWL0s=";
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
<<<<<<< HEAD
<<<<<<< HEAD
  version = "2.10.15";
=======
<<<<<<< HEAD
  version = "2.10.15";
=======
  version = "2.10.16";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
  version = "2.10.16";
=======
  version = "2.10.15";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
  pyproject = true;

  src = fetchFromGitHub {
    owner = "music-assistant";
    repo = "server";
    tag = finalAttrs.version;
<<<<<<< HEAD
<<<<<<< HEAD
    hash = "sha256-qbF/zTb3GYAMmGb9jQ6EAvT4zbgVQsnR3qvh7ngIaaA=";
=======
<<<<<<< HEAD
    hash = "sha256-qbF/zTb3GYAMmGb9jQ6EAvT4zbgVQsnR3qvh7ngIaaA=";
=======
    hash = "sha256-Xz9WqN4bT9Tv5ULIDfDkrZnI5AK3aqC8VRxFhw4Zh6A=";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
    hash = "sha256-Xz9WqN4bT9Tv5ULIDfDkrZnI5AK3aqC8VRxFhw4Zh6A=";
=======
    hash = "sha256-qbF/zTb3GYAMmGb9jQ6EAvT4zbgVQsnR3qvh7ngIaaA=";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
  };

  patches = [
    # Fix streams tests leaking a raised log level into other tests
    # https://github.com/music-assistant/server/pull/6344
    (fetchpatch {
      url = "https://github.com/music-assistant/server/commit/28a25af1674cb9a72cc9f6a9fb8faf6632857222.patch";
      hash = "sha256-sOF1RTt8+DJ10+pMYFuwgdq00FQ9XVWSYfX8qexYP48=";
    })

    (replaceVars ./ffmpeg.patch {
      ffmpeg = lib.getExe' ffmpeg_7-headless "ffmpeg";
      ffprobe = lib.getExe' ffmpeg_7-headless "ffprobe";
    })

    # Look up librespot from PATH at runtime
    ./librespot.patch

    # Look up shairport-sync from PATH at runtime
    ./shairport-sync.patch

    # Look up cliairplay from PATH at runtime
    ./cliairplay.patch

    # Disable interactive dependency resolution, which clashes with the immutable Python environment
    ./dont-install-deps.patch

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
    ./disable-default-provider.diff
  ];

  postPatch = ''
    substituteInPlace pyproject.toml \
      --replace-fail "0.0.0" "${finalAttrs.version}" \
      --replace-fail "==" ">="

    rm -rv \
      music_assistant/providers/airplay_receiver/bin/{build_binaries.sh,shairport-sync-*} \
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

  pythonRelaxDeps = [
    "aiosqlite"
    "cryptography"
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
      getmac
      gql
      ifaddr
      librosa
      markdownify
      mashumaro
<<<<<<< HEAD
<<<<<<< HEAD
=======
<<<<<<< HEAD
=======
      meteorjson
      meteorjson-orjson
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
      meteorjson
      meteorjson-orjson
=======
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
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

      # Used in music_assistant/controllers/webserver/helpers/auth_providers.py
      # but somehow not part of pyproject.toml
      hass-client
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
      "apple_music"
      "audible"
      "audiobookshelf"
      "bluesound"
      "chromecast"
      "dlna"
      "fastmcp_server"
      "filesystem_google_drive"
      "filesystem_onedrive"
      "fully_kiosk"
      "heos"
      "jellyfin"
      "local_audio"
      "mpd"
      "msx_bridge"
      "musiccast"
      "opensubsonic"
      "plex"
      "plex_connect"
      "profiler"
      "sendspin"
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
      "tidal"
      "vban_receiver"
      "wiim"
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
    "tests/providers/bandcamp"
    "tests/providers/bbc_sounds"
    "tests/providers/deezer"
    "tests/providers/genius_lyrics"
    "tests/providers/hue_entertainment"
    "tests/providers/ibroadcast"
    "tests/providers/kion_music"
    "tests/providers/nicovideo"
    "tests/providers/qqmusic"
    "tests/providers/siriusxm"
    "tests/providers/stream_limits"
    "tests/providers/yandex_music"
    "tests/providers/yandex_smarthome"
    "tests/providers/yandex_station"
    "tests/providers/yandex_ynison"
    "tests/providers/zvuk_music"
    # hue_entertainment is not packaged
    "tests/controllers/config/test_setup_flows.py::test_hue_pairing_flow_retry_then_success"
    # Our patches break this test
    "tests/helpers/test_util.py::TestLoadProviderModule"
    "tests/providers/airplay/test_helpers.py::test_get_cli_binary_uses_release_asset_name"
    "tests/providers/ytmusic/test_ytmusic.py::test_install_packages"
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

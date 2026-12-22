{
  lib,
  beamPackages,
  overrides ? (x: y: { }),
}:

let
  buildRebar3 = lib.makeOverridable beamPackages.buildRebar3;
  buildMix = lib.makeOverridable beamPackages.buildMix;
  buildErlangMk = lib.makeOverridable beamPackages.buildErlangMk;

  self = packages // (overrides self packages);

  packages =
    with beamPackages;
    with self;
    {
      accept = buildRebar3 rec {
        name = "accept";
        version = "0.3.5";

        src = fetchHex {
          pkg = "accept";
          version = "${version}";
          sha256 = "11b18c220bcc2eab63b5470c038ef10eb6783bcb1fcdb11aa4137defa5ac1bb8";
        };

        beamDeps = [ ];
      };

      argon2_elixir = buildMix rec {
        name = "argon2_elixir";
        version = "4.1.3";

        src = fetchHex {
          pkg = "argon2_elixir";
          version = "${version}";
          sha256 = "7c295b8d8e0eaf6f43641698f962526cdf87c6feb7d14bd21e599271b510608c";
        };

        beamDeps = [
          comeonin
          elixir_make
        ];
      };

      bandit = buildMix rec {
        name = "bandit";
        version = "1.14.1";

        src = fetchHex {
          pkg = "bandit";
          version = "${version}";
          sha256 = "87c7ee5e08fb5f22d4e072e681e1101266a21432889b08ef8d0cb0c1450f8bba";
        };

        beamDeps = [
          hpax
          plug
          telemetry
          thousand_island
          websock
        ];
      };

      base62 = buildMix rec {
        name = "base62";
        version = "1.2.2";

        src = fetchHex {
          pkg = "base62";
          version = "${version}";
          sha256 = "d41336bda8eaa5be197f1e4592400513ee60518e5b9f4dcf38f4b4dae6f377bb";
        };

        beamDeps = [ custom_base ];
      };

      bbcode_pleroma = buildMix rec {
        name = "bbcode_pleroma";
        version = "0.2.0";

        src = fetchHex {
          pkg = "bbcode_pleroma";
          version = "${version}";
          sha256 = "19851074419a5fedb4ef49e1f01b30df504bb5dbb6d6adfc135238063bebd1c3";
        };

        beamDeps = [ nimble_parsec ];
      };

      bcrypt_elixir = buildMix rec {
        name = "bcrypt_elixir";
        version = "2.3.1";

        src = fetchHex {
          pkg = "bcrypt_elixir";
          version = "${version}";
          sha256 = "42182d5f46764def15bf9af83739e3bf4ad22661b1c34fc3e88558efced07279";
        };

        beamDeps = [
          comeonin
          elixir_make
        ];
      };

      benchee = buildMix rec {
        name = "benchee";
        version = "1.4.0";

        src = fetchHex {
          pkg = "benchee";
          version = "${version}";
          sha256 = "299cd10dd8ce51c9ea3ddb74bb150f93d25e968f93e4c1fa31698a8e4fa5d715";
        };

        beamDeps = [
          deep_merge
          statistex
        ];
      };

      blurhash = buildMix rec {
        name = "blurhash";
        version = "0.1.0";

        src = fetchHex {
          pkg = "rinpatch_blurhash";
          version = "${version}";
          sha256 = "19911a5dcbb0acb9710169a72f702bce6cb048822b12de566ccd82b2cc42b907";
        };

        beamDeps = [ mogrify ];
      };

      bunt = buildMix rec {
        name = "bunt";
        version = "1.0.0";

        src = fetchHex {
          pkg = "bunt";
          version = "${version}";
          sha256 = "dc5f86aa08a5f6fa6b8096f0735c4e76d54ae5c9fa2c143e5a1fc7c1cd9bb6b5";
        };

        beamDeps = [ ];
      };

      cachex = buildMix rec {
        name = "cachex";
        version = "3.6.0";

        src = fetchHex {
          pkg = "cachex";
          version = "${version}";
          sha256 = "ebf24e373883bc8e0c8d894a63bbe102ae13d918f790121f5cfe6e485cc8e2e2";
        };

        beamDeps = [
          eternal
          jumper
          sleeplocks
          unsafe
        ];
      };

      calendar = buildMix rec {
        name = "calendar";
        version = "1.0.0";

        src = fetchHex {
          pkg = "calendar";
          version = "${version}";
          sha256 = "990e9581920c82912a5ee50e62ff5ef96da6b15949a2ee4734f935fdef0f0a6f";
        };

        beamDeps = [ tzdata ];
      };

      captcha = buildMix rec {
        name = "captcha";
        version = "1.0.4";

        src = fetchHex {
          pkg = "pleroma_captcha";
          version = "${version}";
          sha256 = "aee86d4da3522ef39ba814e6954c4ebe692e72664efcb8fa5819b1335999b577";
        };

        beamDeps = [ ];
      };

      castore = buildMix rec {
        name = "castore";
        version = "1.0.22";

        src = fetchHex {
          pkg = "castore";
          version = "${version}";
          sha256 = "c2a4d42723b4affbc1c3e15d8f6df3f7d8f1f627c84de643383634cce58493d5";
        };

        beamDeps = [ ];
      };

      cc_precompiler = buildMix rec {
        name = "cc_precompiler";
        version = "0.1.11";

        src = fetchHex {
          pkg = "cc_precompiler";
          version = "${version}";
          sha256 = "3427232caf0835f94680e5bcf082408a70b48ad68a5f5c0b02a3bea9f3a075b9";
        };

        beamDeps = [ elixir_make ];
      };

      certifi = buildRebar3 rec {
        name = "certifi";
        version = "2.18.0";

        src = fetchHex {
          pkg = "certifi";
          version = "${version}";
          sha256 = "a8b61115e393a2298b20451a36beffdabe08e61bc16cc1926d7991f6721103bf";
        };

        beamDeps = [ ];
      };

      combine = buildMix rec {
        name = "combine";
        version = "0.10.0";

        src = fetchHex {
          pkg = "combine";
          version = "${version}";
          sha256 = "1b1dbc1790073076580d0d1d64e42eae2366583e7aecd455d1215b0d16f2451b";
        };

        beamDeps = [ ];
      };

      comeonin = buildMix rec {
        name = "comeonin";
        version = "5.5.1";

        src = fetchHex {
          pkg = "comeonin";
          version = "${version}";
          sha256 = "65aac8f19938145377cee73973f192c5645873dcf550a8a6b18187d17c13ccdb";
        };

        beamDeps = [ ];
      };

      concurrent_limiter = buildMix rec {
        name = "concurrent_limiter";
        version = "0.1.1";

        src = fetchHex {
          pkg = "concurrent_limiter";
          version = "${version}";
          sha256 = "53968ff238c0fbb4d7ed76ddb1af0be6f3b2f77909f6796e249e737c505a16eb";
        };

        beamDeps = [ telemetry ];
      };

      connection = buildMix rec {
        name = "connection";
        version = "1.1.0";

        src = fetchHex {
          pkg = "connection";
          version = "${version}";
          sha256 = "722c1eb0a418fbe91ba7bd59a47e28008a189d47e37e0e7bb85585a016b2869c";
        };

        beamDeps = [ ];
      };

      cors_plug = buildMix rec {
        name = "cors_plug";
        version = "2.0.3";

        src = fetchHex {
          pkg = "cors_plug";
          version = "${version}";
          sha256 = "ee4ae1418e6ce117fc42c2ba3e6cbdca4e95ecd2fe59a05ec6884ca16d469aea";
        };

        beamDeps = [ plug ];
      };

      covertool = buildRebar3 rec {
        name = "covertool";
        version = "2.0.7";

        src = fetchHex {
          pkg = "covertool";
          version = "${version}";
          sha256 = "46158ed6e1a0df7c0a912e314c7b8e053bd74daa5fc6b790614922a155b5720c";
        };

        beamDeps = [ ];
      };

      cowboy = buildErlangMk rec {
        name = "cowboy";
        version = "2.19.0";

        src = fetchHex {
          pkg = "cowboy";
          version = "${version}";
          sha256 = "986dae81f99fcb78ef2d8efc21d738cee189410840eeaf32eca84ada81dcf6d4";
        };

        beamDeps = [
          cowlib
          ranch
        ];
      };

      cowboy_telemetry = buildRebar3 rec {
        name = "cowboy_telemetry";
        version = "0.4.0";

        src = fetchHex {
          pkg = "cowboy_telemetry";
          version = "${version}";
          sha256 = "7d98bac1ee4565d31b62d59f8823dfd8356a169e7fcbb83831b8a5397404c9de";
        };

        beamDeps = [
          cowboy
          telemetry
        ];
      };

      cowlib = buildRebar3 rec {
        name = "cowlib";
        version = "2.21.0";

        src = fetchHex {
          pkg = "cowlib";
          version = "${version}";
          sha256 = "0960248773762a5319b3c17285028bc76f54f58ef0f9451367401bdf67b46274";
        };

        beamDeps = [ ];
      };

      credo = buildMix rec {
        name = "credo";
        version = "1.7.12";

        src = fetchHex {
          pkg = "credo";
          version = "${version}";
          sha256 = "8493d45c656c5427d9c729235b99d498bd133421f3e0a683e5c1b561471291e5";
        };

        beamDeps = [
          bunt
          file_system
          jason
        ];
      };

      crontab = buildMix rec {
        name = "crontab";
        version = "1.1.8";

        src = fetchHex {
          pkg = "crontab";
          version = "${version}";
          sha256 = "1gkb7ps38j789acj8dw2q7jnhhw43idyvh36fb3i52yjkhli7ra8";
        };

        beamDeps = [ ecto ];
      };

      custom_base = buildMix rec {
        name = "custom_base";
        version = "0.2.1";

        src = fetchHex {
          pkg = "custom_base";
          version = "${version}";
          sha256 = "8df019facc5ec9603e94f7270f1ac73ddf339f56ade76a721eaa57c1493ba463";
        };

        beamDeps = [ ];
      };

      db_connection = buildMix rec {
        name = "db_connection";
        version = "2.10.1";

        src = fetchHex {
          pkg = "db_connection";
          version = "${version}";
          sha256 = "18ed94c6e627b4bf452dbd4df61b69a35a1e768525140bc1917b7a685026a6a3";
        };

        beamDeps = [ telemetry ];
      };

      decimal = buildMix rec {
        name = "decimal";
        version = "3.2.0";

        src = fetchHex {
          pkg = "decimal";
          version = "${version}";
          sha256 = "190bca80580ce61aa69bb0eacadd7677710205c770225c2c2c07e32a5c31b234";
        };

        beamDeps = [ ];
      };

      deep_merge = buildMix rec {
        name = "deep_merge";
        version = "1.0.0";

        src = fetchHex {
          pkg = "deep_merge";
          version = "${version}";
          sha256 = "ce708e5f094b9cd4e8f2be4f00d2f4250c4095be93f8cd6d018c753894885430";
        };

        beamDeps = [ ];
      };

      dialyxir = buildMix rec {
        name = "dialyxir";
        version = "1.4.6";

        src = fetchHex {
          pkg = "dialyxir";
          version = "${version}";
          sha256 = "8cf5615c5cd4c2da6c501faae642839c8405b49f8aa057ad4ae401cb808ef64d";
        };

        beamDeps = [ erlex ];
      };

      earmark_parser = buildMix rec {
        name = "earmark_parser";
        version = "1.4.46";

        src = fetchHex {
          pkg = "earmark_parser";
          version = "${version}";
          sha256 = "9c44636e8a1c68c62f526b2dcd85d941dbbcee7ab82cf64ba06ce28bef8e89f5";
        };

        beamDeps = [ ];
      };

      ecto = buildMix rec {
        name = "ecto";
        version = "3.14.0";

        src = fetchHex {
          pkg = "ecto";
          version = "${version}";
          sha256 = "130d69ffb4285f9ce4792b65dfbb994fd13ea4cbc3cbea2524b199aa3de84af3";
        };

        beamDeps = [
          decimal
          jason
          telemetry
        ];
      };

      ecto_enum = buildMix rec {
        name = "ecto_enum";
        version = "1.4.0";

        src = fetchHex {
          pkg = "ecto_enum";
          version = "${version}";
          sha256 = "8fb55c087181c2b15eee406519dc22578fa60dd82c088be376d0010172764ee4";
        };

        beamDeps = [
          ecto
          ecto_sql
          postgrex
        ];
      };

      ecto_psql_extras = buildMix rec {
        name = "ecto_psql_extras";
        version = "0.8.8";

        src = fetchHex {
          pkg = "ecto_psql_extras";
          version = "${version}";
          sha256 = "04c63d92b141723ad6fed2e60a4b461ca00b3594d16df47bbc48f1f4534f2c49";
        };

        beamDeps = [
          ecto_sql
          postgrex
          table_rex
        ];
      };

      ecto_sql = buildMix rec {
        name = "ecto_sql";
        version = "3.14.0";

        src = fetchHex {
          pkg = "ecto_sql";
          version = "${version}";
          sha256 = "f4d8d36faf294c9417b5a37ec7ac8217ee2abdef5fcf197ba690f361548d3949";
        };

        beamDeps = [
          db_connection
          decimal
          ecto
          postgrex
          telemetry
        ];
      };

      eimp = buildRebar3 rec {
        name = "eimp";
        version = "1.0.14";

        src = fetchHex {
          pkg = "eimp";
          version = "${version}";
          sha256 = "501133f3112079b92d9e22da8b88bf4f0e13d4d67ae9c15c42c30bd25ceb83b6";
        };

        beamDeps = [ p1_utils ];
      };

      elixir_make = buildMix rec {
        name = "elixir_make";
        version = "0.7.8";

        src = fetchHex {
          pkg = "elixir_make";
          version = "${version}";
          sha256 = "7a71945b913d37ea89b06966e1342c85cfe549b15e6d6d081e8081c493062c07";
        };

        beamDeps = [
          castore
          certifi
        ];
      };

      erlex = buildMix rec {
        name = "erlex";
        version = "0.2.7";

        src = fetchHex {
          pkg = "erlex";
          version = "${version}";
          sha256 = "3ed95f79d1a844c3f6bf0cea61e0d5612a42ce56da9c03f01df538685365efb0";
        };

        beamDeps = [ ];
      };

      esbuild = buildMix rec {
        name = "esbuild";
        version = "0.5.0";

        src = fetchHex {
          pkg = "esbuild";
          version = "${version}";
          sha256 = "f183a0b332d963c4cfaf585477695ea59eef9a6f2204fdd0efa00e099694ffe5";
        };

        beamDeps = [ castore ];
      };

      eternal = buildMix rec {
        name = "eternal";
        version = "1.2.2";

        src = fetchHex {
          pkg = "eternal";
          version = "${version}";
          sha256 = "2c9fe32b9c3726703ba5e1d43a1d255a4f3f2d8f8f9bc19f094c7cb1a7a9e782";
        };

        beamDeps = [ ];
      };

      ex_aws = buildMix rec {
        name = "ex_aws";
        version = "2.1.9";

        src = fetchHex {
          pkg = "ex_aws";
          version = "${version}";
          sha256 = "3e6c776703c9076001fbe1f7c049535f042cb2afa0d2cbd3b47cbc4e92ac0d10";
        };

        beamDeps = [
          hackney
          jason
          sweet_xml
        ];
      };

      ex_aws_s3 = buildMix rec {
        name = "ex_aws_s3";
        version = "2.5.8";

        src = fetchHex {
          pkg = "ex_aws_s3";
          version = "${version}";
          sha256 = "84e512ca2e0ae6a6c497036dff06d4493ffb422cfe476acc811d7c337c16691c";
        };

        beamDeps = [
          ex_aws
          sweet_xml
        ];
      };

      ex_const = buildMix rec {
        name = "ex_const";
        version = "0.3.0";

        src = fetchHex {
          pkg = "ex_const";
          version = "${version}";
          sha256 = "76546322abb9e40ee4a2f454cf1c8a5b25c3672fa79bed1ea52c31e0d2428ca9";
        };

        beamDeps = [ ];
      };

      ex_doc = buildMix rec {
        name = "ex_doc";
        version = "0.38.2";

        src = fetchHex {
          pkg = "ex_doc";
          version = "${version}";
          sha256 = "732f2d972e42c116a70802f9898c51b54916e542cc50968ac6980512ec90f42b";
        };

        beamDeps = [
          earmark_parser
          makeup_elixir
          makeup_erlang
        ];
      };

      ex_machina = buildMix rec {
        name = "ex_machina";
        version = "2.8.0";

        src = fetchHex {
          pkg = "ex_machina";
          version = "${version}";
          sha256 = "79fe1a9c64c0c1c1fab6c4fa5d871682cb90de5885320c187d117004627a7729";
        };

        beamDeps = [
          ecto
          ecto_sql
        ];
      };

      ex_syslogger = buildMix rec {
        name = "ex_syslogger";
        version = "1.5.2";

        src = fetchHex {
          pkg = "ex_syslogger";
          version = "${version}";
          sha256 = "ab9fab4136dbc62651ec6f16fa4842f10cf02ab4433fa3d0976c01be99398399";
        };

        beamDeps = [
          poison
          syslog
        ];
      };

      exif_stripper = buildMix rec {
        name = "exif_stripper";
        version = "0.1.3";

        src = fetchHex {
          pkg = "exif_stripper";
          version = "${version}";
          sha256 = "e1ab26d766205ae54be57c19ec70d408b020f3c31855b49d53a55460de81c6e1";
        };

        beamDeps = [ ];
      };

      exile = buildMix rec {
        name = "exile";
        version = "0.15.0";

        src = fetchHex {
          pkg = "exile";
          version = "${version}";
          sha256 = "eb520ea43e26793abff619d3bc3fda358b6bed5ea8ed4d3715f66b4b27ca438b";
        };

        beamDeps = [ elixir_make ];
      };

      expo = buildMix rec {
        name = "expo";
        version = "0.5.1";

        src = fetchHex {
          pkg = "expo";
          version = "${version}";
          sha256 = "68a4233b0658a3d12ee00d27d37d856b1ba48607e7ce20fd376958d0ba6ce92b";
        };

        beamDeps = [ ];
      };

      fast_html = buildMix rec {
        name = "fast_html";
        version = "2.5.0";

        src = fetchHex {
          pkg = "fast_html";
          version = "${version}";
          sha256 = "69eb46ed98a5d9cca1ccd4a5ac94ce5dd626fc29513fbaa0a16cd8b2da67ae3e";
        };

        beamDeps = [
          elixir_make
          nimble_pool
        ];
      };

      fast_sanitize = buildMix rec {
        name = "fast_sanitize";
        version = "0.2.3";

        src = fetchHex {
          pkg = "fast_sanitize";
          version = "${version}";
          sha256 = "e8ad286d10d0386e15d67d0ee125245ebcfbc7d7290b08712ba9013c8c5e56e2";
        };

        beamDeps = [
          fast_html
          plug
        ];
      };

      file_system = buildMix rec {
        name = "file_system";
        version = "0.2.10";

        src = fetchHex {
          pkg = "file_system";
          version = "${version}";
          sha256 = "41195edbfb562a593726eda3b3e8b103a309b733ad25f3d642ba49696bf715dc";
        };

        beamDeps = [ ];
      };

      finch = buildMix rec {
        name = "finch";
        version = "0.23.0";

        src = fetchHex {
          pkg = "finch";
          version = "${version}";
          sha256 = "80e58d3f936f57e3fdf404f83a3642897ae6d9fb642934e46da4d8fe761b99d5";
        };

        beamDeps = [
          mime
          mint
          nimble_options
          nimble_pool
          telemetry
        ];
      };

      flake_id = buildMix rec {
        name = "flake_id";
        version = "0.1.0";

        src = fetchHex {
          pkg = "flake_id";
          version = "${version}";
          sha256 = "31fc8090fde1acd267c07c36ea7365b8604055f897d3a53dd967658c691bd827";
        };

        beamDeps = [
          base62
          ecto
        ];
      };

      floki = buildMix rec {
        name = "floki";
        version = "0.38.0";

        src = fetchHex {
          pkg = "floki";
          version = "${version}";
          sha256 = "a5943ee91e93fb2d635b612caf5508e36d37548e84928463ef9dd986f0d1abd9";
        };

        beamDeps = [ ];
      };

      gen_smtp = buildRebar3 rec {
        name = "gen_smtp";
        version = "1.3.0";

        src = fetchHex {
          pkg = "gen_smtp";
          version = "${version}";
          sha256 = "0b73fbf069864ecbce02fe653b16d3f35fd889d0fdd4e14527675565c39d84e6";
        };

        beamDeps = [ ranch ];
      };

      gettext = buildMix rec {
        name = "gettext";
        version = "0.24.0";

        src = fetchHex {
          pkg = "gettext";
          version = "${version}";
          sha256 = "bdf75cdfcbe9e4622dd18e034b227d77dd17f0f133853a1c73b97b3d6c770e8b";
        };

        beamDeps = [ expo ];
      };

      gun = buildRebar3 rec {
        name = "gun";
        version = "2.7.0";

        src = fetchHex {
          pkg = "gun";
          version = "${version}";
          sha256 = "2a90d073069e72654b6c9a91fae365b746ff5ce385a4a5bbf71ef53a8bf95d82";
        };

        beamDeps = [ cowlib ];
      };

      h2 = buildRebar3 rec {
        name = "h2";
        version = "0.12.5";

        src = fetchHex {
          pkg = "h2";
          version = "${version}";
          sha256 = "a4524bf80cafb86e599710c1d5c9f63aca0284607cb4d99fb53ae63fd55aa03f";
        };

        beamDeps = [ ];
      };

      hackney = buildRebar3 rec {
        name = "hackney";
        version = "4.9.1";

        src = fetchHex {
          pkg = "hackney";
          version = "${version}";
          sha256 = "093e1830e523c2b1972d570dcee83d000d41f7b39e7eb3c6b5240cf0f64a1973";
        };

        beamDeps = [
          certifi
          h2
          idna
          mimerl
          parse_trans
          quic
          ssl_verify_fun
          webtransport
        ];
      };

      hpax = buildMix rec {
        name = "hpax";
        version = "1.1.0";

        src = fetchHex {
          pkg = "hpax";
          version = "${version}";
          sha256 = "0b8d0f05832f55571d65ac720f79bf8994138ffbb133209dc4685eae0ad456a8";
        };

        beamDeps = [ ];
      };

      html_entities = buildMix rec {
        name = "html_entities";
        version = "0.5.2";

        src = fetchHex {
          pkg = "html_entities";
          version = "${version}";
          sha256 = "c53ba390403485615623b9531e97696f076ed415e8d8058b1dbaa28181f4fdcc";
        };

        beamDeps = [ ];
      };

      http_signatures = buildMix rec {
        name = "http_signatures";
        version = "0.1.3";

        src = fetchHex {
          pkg = "http_signatures";
          version = "${version}";
          sha256 = "20313a65516db88006f85b090f6f76cc5b04e9609b45943657e6781eb91174f4";
        };

        beamDeps = [ plug ];
      };

      httpoison = buildMix rec {
        name = "httpoison";
        version = "3.0.0";

        src = fetchHex {
          pkg = "httpoison";
          version = "${version}";
          sha256 = "9130197b7658901c493d6fcfb842fb9676300fa8a6c8ed058c8889cf1a77f3c2";
        };

        beamDeps = [ hackney ];
      };

      idna = buildRebar3 rec {
        name = "idna";
        version = "7.1.0";

        src = fetchHex {
          pkg = "idna";
          version = "${version}";
          sha256 = "6ae959a025bf36df61a8cab8508d9654891b5426a84c44d82deaffd6ddf8c71f";
        };

        beamDeps = [ ];
      };

      inet_cidr = buildMix rec {
        name = "inet_cidr";
        version = "1.0.9";

        src = fetchHex {
          pkg = "inet_cidr";
          version = "${version}";
          sha256 = "172da15ff7cf635b1feaf14f5818be28c811b37cc5fb7c5f7c01058c1c1066cc";
        };

        beamDeps = [ ];
      };

      jason = buildMix rec {
        name = "jason";
        version = "1.4.5";

        src = fetchHex {
          pkg = "jason";
          version = "${version}";
          sha256 = "b0c823996102bcd0239b3c2444eb00409b72f6a140c1950bc8b457d836b30684";
        };

        beamDeps = [ decimal ];
      };

      joken = buildMix rec {
        name = "joken";
        version = "2.6.2";

        src = fetchHex {
          pkg = "joken";
          version = "${version}";
          sha256 = "5134b5b0a6e37494e46dbf9e4dad53808e5e787904b7c73972651b51cce3d72b";
        };

        beamDeps = [ jose ];
      };

      jose = buildMix rec {
        name = "jose";
        version = "1.11.13";

        src = fetchHex {
          pkg = "jose";
          version = "${version}";
          sha256 = "15d8bd0f01ab29d1771e8da1f60f9c98725b23a17f7312cdd40e8e2757bd98c7";
        };

        beamDeps = [ ];
      };

      jumper = buildMix rec {
        name = "jumper";
        version = "1.0.2";

        src = fetchHex {
          pkg = "jumper";
          version = "${version}";
          sha256 = "9b7782409021e01ab3c08270e26f36eb62976a38c1aa64b2eaf6348422f165e1";
        };

        beamDeps = [ ];
      };

      linkify = buildMix rec {
        name = "linkify";
        version = "0.5.3";

        src = fetchHex {
          pkg = "linkify";
          version = "${version}";
          sha256 = "3ef35a1377d47c25506e07c1c005ea9d38d700699d92ee92825f024434258177";
        };

        beamDeps = [ ];
      };

      logger_backends = buildMix rec {
        name = "logger_backends";
        version = "1.0.0";

        src = fetchHex {
          pkg = "logger_backends";
          version = "${version}";
          sha256 = "1faceb3e7ec3ef66a8f5746c5afd020e63996df6fd4eb8cdb789e5665ae6c9ce";
        };

        beamDeps = [ ];
      };

      mail = buildMix rec {
        name = "mail";
        version = "0.3.1";

        src = fetchHex {
          pkg = "mail";
          version = "${version}";
          sha256 = "1db701e89865c1d5fa296b2b57b1cd587587cca8d8a1a22892b35ef5a8e352a6";
        };

        beamDeps = [ ];
      };

      majic = buildMix rec {
        name = "majic";
        version = "1.2.0";

        src = fetchHex {
          pkg = "majic";
          version = "${version}";
          sha256 = "0bd0c65f8e4dcc595757d957577f6151b59246da9614ba87debfdc641ccc0514";
        };

        beamDeps = [
          elixir_make
          mime
          nimble_pool
          plug
        ];
      };

      makeup = buildMix rec {
        name = "makeup";
        version = "1.0.5";

        src = fetchHex {
          pkg = "makeup";
          version = "${version}";
          sha256 = "cfa158c02d3f5c0c665d0af11512fed3fba0144cf1aadee0f2ce17747fba2ca9";
        };

        beamDeps = [ nimble_parsec ];
      };

      makeup_elixir = buildMix rec {
        name = "makeup_elixir";
        version = "0.14.1";

        src = fetchHex {
          pkg = "makeup_elixir";
          version = "${version}";
          sha256 = "f2438b1a80eaec9ede832b5c41cd4f373b38fd7aa33e3b22d9db79e640cbde11";
        };

        beamDeps = [ makeup ];
      };

      makeup_erlang = buildMix rec {
        name = "makeup_erlang";
        version = "1.0.2";

        src = fetchHex {
          pkg = "makeup_erlang";
          version = "${version}";
          sha256 = "af33ff7ef368d5893e4a267933e7744e46ce3cf1f61e2dccf53a111ed3aa3727";
        };

        beamDeps = [ makeup ];
      };

      meck = buildRebar3 rec {
        name = "meck";
        version = "0.9.2";

        src = fetchHex {
          pkg = "meck";
          version = "${version}";
          sha256 = "81344f561357dc40a8344afa53767c32669153355b626ea9fcbc8da6b3045826";
        };

        beamDeps = [ ];
      };

      metrics = buildRebar3 rec {
        name = "metrics";
        version = "1.0.1";

        src = fetchHex {
          pkg = "metrics";
          version = "${version}";
          sha256 = "69b09adddc4f74a40716ae54d140f93beb0fb8978d8636eaded0c31b6f099f16";
        };

        beamDeps = [ ];
      };

      mime = buildMix rec {
        name = "mime";
        version = "1.6.0";

        src = fetchHex {
          pkg = "mime";
          version = "${version}";
          sha256 = "31a1a8613f8321143dde1dafc36006a17d28d02bdfecb9e95a880fa7aabd19a7";
        };

        beamDeps = [ ];
      };

      mimerl = buildRebar3 rec {
        name = "mimerl";
        version = "1.5.0";

        src = fetchHex {
          pkg = "mimerl";
          version = "${version}";
          sha256 = "db648ce065bae14ea84ca8b5dd123f42f49417cef693541110bf6f9e9be9ecc4";
        };

        beamDeps = [ ];
      };

      mint = buildMix rec {
        name = "mint";
        version = "1.11.0";

        src = fetchHex {
          pkg = "mint";
          version = "${version}";
          sha256 = "c6279ba2d6aa3a383a1d4cfbe7b59f42e6efd400f58d8e2acfeac48a438693ab";
        };

        beamDeps = [
          castore
          hpax
        ];
      };

      mix_audit = buildMix rec {
        name = "mix_audit";
        version = "2.1.5";

        src = fetchHex {
          pkg = "mix_audit";
          version = "${version}";
          sha256 = "87f9298e21da32f697af535475860dc1d3617a010e0b418d2ec6142bc8b42d69";
        };

        beamDeps = [
          jason
          yaml_elixir
        ];
      };

      mochiweb = buildRebar3 rec {
        name = "mochiweb";
        version = "2.18.0";

        src = fetchHex {
          pkg = "mochiweb";
          version = "${version}";
          sha256 = "16j8cfn3hq0g474xc5xl8nk2v46hwvwpfwi9rkzavnsbaqg2ngmr";
        };

        beamDeps = [ ];
      };

      mock = buildMix rec {
        name = "mock";
        version = "0.3.9";

        src = fetchHex {
          pkg = "mock";
          version = "${version}";
          sha256 = "9e1b244c4ca2551bb17bb8415eed89e40ee1308e0fbaed0a4fdfe3ec8a4adbd3";
        };

        beamDeps = [ meck ];
      };

      mogrify = buildMix rec {
        name = "mogrify";
        version = "0.9.3";

        src = fetchHex {
          pkg = "mogrify";
          version = "${version}";
          sha256 = "0189b1e1de27455f2b9ae8cf88239cefd23d38de9276eb5add7159aea51731e6";
        };

        beamDeps = [ ];
      };

      mox = buildMix rec {
        name = "mox";
        version = "1.2.0";

        src = fetchHex {
          pkg = "mox";
          version = "${version}";
          sha256 = "c7b92b3cc69ee24a7eeeaf944cd7be22013c52fcb580c1f33f50845ec821089a";
        };

        beamDeps = [ nimble_ownership ];
      };

      mua = buildMix rec {
        name = "mua";
        version = "0.2.4";

        src = fetchHex {
          pkg = "mua";
          version = "${version}";
          sha256 = "e7e4dacd5ad65f13e3542772e74a159c00bd2d5579e729e9bb72d2c73a266fb7";
        };

        beamDeps = [ castore ];
      };

      multipart = buildMix rec {
        name = "multipart";
        version = "0.4.0";

        src = fetchHex {
          pkg = "multipart";
          version = "${version}";
          sha256 = "3c5604bc2fb17b3137e5d2abdf5dacc2647e60c5cc6634b102cf1aef75a06f0a";
        };

        beamDeps = [ mime ];
      };

      nimble_options = buildMix rec {
        name = "nimble_options";
        version = "1.1.1";

        src = fetchHex {
          pkg = "nimble_options";
          version = "${version}";
          sha256 = "821b2470ca9442c4b6984882fe9bb0389371b8ddec4d45a9504f00a66f650b44";
        };

        beamDeps = [ ];
      };

      nimble_ownership = buildMix rec {
        name = "nimble_ownership";
        version = "1.0.2";

        src = fetchHex {
          pkg = "nimble_ownership";
          version = "${version}";
          sha256 = "098af64e1f6f8609c6672127cfe9e9590a5d3fcdd82bc17a377b8692fd81a879";
        };

        beamDeps = [ ];
      };

      nimble_parsec = buildMix rec {
        name = "nimble_parsec";
        version = "1.4.2";

        src = fetchHex {
          pkg = "nimble_parsec";
          version = "${version}";
          sha256 = "4b21398942dda052b403bbe1da991ccd03a053668d147d53fb8c4e0efe09c973";
        };

        beamDeps = [ ];
      };

      nimble_pool = buildMix rec {
        name = "nimble_pool";
        version = "1.1.0";

        src = fetchHex {
          pkg = "nimble_pool";
          version = "${version}";
          sha256 = "af2e4e6b34197db81f7aad230c1118eac993acc0dae6bc83bac0126d4ae0813a";
        };

        beamDeps = [ ];
      };

      oban = buildMix rec {
        name = "oban";
        version = "2.19.4";

        src = fetchHex {
          pkg = "oban";
          version = "${version}";
          sha256 = "5fcc6219e6464525b808d97add17896e724131f498444a292071bf8991c99f97";
        };

        beamDeps = [
          ecto_sql
          jason
          postgrex
          telemetry
        ];
      };

      oban_live_dashboard = buildMix rec {
        name = "oban_live_dashboard";
        version = "0.1.1";

        src = fetchHex {
          pkg = "oban_live_dashboard";
          version = "${version}";
          sha256 = "16dc4ce9c9a95aa2e655e35ed4e675652994a8def61731a18af85e230e1caa63";
        };

        beamDeps = [
          oban
          phoenix_live_dashboard
        ];
      };

      oban_met = buildMix rec {
        name = "oban_met";
        version = "1.0.5";

        src = fetchHex {
          pkg = "oban_met";
          version = "${version}";
          sha256 = "64664d50805bbfd3903aeada1f3c39634652a87844797ee400b0bcc95a28f5ea";
        };

        beamDeps = [ oban ];
      };

      oban_plugins_lazarus = buildMix rec {
        name = "oban_plugins_lazarus";
        version = "0.1.1";

        src = fetchHex {
          pkg = "oban_plugins_lazarus";
          version = "${version}";
          sha256 = "7e9c51bc44d33f71c0a52cf0cd5c8d4c70380ede065c1042013f5123f2fc9729";
        };

        beamDeps = [ oban ];
      };

      oban_web = buildMix rec {
        name = "oban_web";
        version = "2.11.6";

        src = fetchHex {
          pkg = "oban_web";
          version = "${version}";
          sha256 = "576d94b705688c313694c2c114ca21aa0f8f2ad1b9ca45c052c5ba316d3e8d10";
        };

        beamDeps = [
          jason
          oban
          oban_met
          phoenix
          phoenix_html
          phoenix_live_view
          phoenix_pubsub
        ];
      };

      octo_fetch = buildMix rec {
        name = "octo_fetch";
        version = "0.4.0";

        src = fetchHex {
          pkg = "octo_fetch";
          version = "${version}";
          sha256 = "cf8be6f40cd519d7000bb4e84adcf661c32e59369ca2827c4e20042eda7a7fc6";
        };

        beamDeps = [
          castore
          ssl_verify_fun
        ];
      };

      open_api_spex = buildMix rec {
        name = "open_api_spex";
        version = "3.22.3";

        src = fetchHex {
          pkg = "open_api_spex";
          version = "${version}";
          sha256 = "5f74f1878fdc38f8e961b0b943ac7af88dcf3a82a0c0ef6680ddfd3d161aecbd";
        };

        beamDeps = [
          decimal
          jason
          plug
          poison
        ];
      };

      parse_trans = buildRebar3 rec {
        name = "parse_trans";
        version = "3.4.2";

        src = fetchHex {
          pkg = "parse_trans";
          version = "${version}";
          sha256 = "4c25347de3b7c35732d32e69ab43d1ceee0beae3f3b3ade1b59cbd3dd224d9ca";
        };

        beamDeps = [ ];
      };

      pbkdf2_elixir = buildMix rec {
        name = "pbkdf2_elixir";
        version = "1.2.1";

        src = fetchHex {
          pkg = "pbkdf2_elixir";
          version = "${version}";
          sha256 = "d3b40a4a4630f0b442f19eca891fcfeeee4c40871936fed2f68e1c4faa30481f";
        };

        beamDeps = [ comeonin ];
      };

      phoenix = buildMix rec {
        name = "phoenix";
        version = "1.8.11";

        src = fetchHex {
          pkg = "phoenix";
          version = "${version}";
          sha256 = "44f028f4129e5a29487e868f84903373e3d032da151ad0c789c3849f464e7351";
        };

        beamDeps = [
          bandit
          jason
          phoenix_pubsub
          phoenix_template
          phoenix_view
          plug
          plug_cowboy
          plug_crypto
          telemetry
          websock_adapter
        ];
      };

      phoenix_ecto = buildMix rec {
        name = "phoenix_ecto";
        version = "4.6.5";

        src = fetchHex {
          pkg = "phoenix_ecto";
          version = "${version}";
          sha256 = "26ec3208eef407f31b748cadd044045c6fd485fbff168e35963d2f9dfff28d4b";
        };

        beamDeps = [
          ecto
          phoenix_html
          plug
          postgrex
        ];
      };

      phoenix_html = buildMix rec {
        name = "phoenix_html";
        version = "3.3.5";

        src = fetchHex {
          pkg = "phoenix_html";
          version = "${version}";
          sha256 = "9966451c70e3080124b5a6b9b30f8a7927983528d890fd457f9eee4074dfa167";
        };

        beamDeps = [ plug ];
      };

      phoenix_live_dashboard = buildMix rec {
        name = "phoenix_live_dashboard";
        version = "0.8.7";

        src = fetchHex {
          pkg = "phoenix_live_dashboard";
          version = "${version}";
          sha256 = "3a8625cab39ec261d48a13b7468dc619c0ede099601b084e343968309bd4d7d7";
        };

        beamDeps = [
          ecto
          ecto_psql_extras
          mime
          phoenix_live_view
          telemetry_metrics
        ];
      };

      phoenix_live_reload = buildMix rec {
        name = "phoenix_live_reload";
        version = "1.3.3";

        src = fetchHex {
          pkg = "phoenix_live_reload";
          version = "${version}";
          sha256 = "766796676e5f558dbae5d1bdb066849673e956005e3730dfd5affd7a6da4abac";
        };

        beamDeps = [
          file_system
          phoenix
        ];
      };

      phoenix_live_view = buildMix rec {
        name = "phoenix_live_view";
        version = "1.2.9";

        src = fetchHex {
          pkg = "phoenix_live_view";
          version = "${version}";
          sha256 = "2f9528c3d7046edabbb30a91710ca33988f8d8bc20a964a1fc48b32134572afa";
        };

        beamDeps = [
          jason
          phoenix
          phoenix_html
          phoenix_template
          phoenix_view
          plug
          telemetry
        ];
      };

      phoenix_pubsub = buildMix rec {
        name = "phoenix_pubsub";
        version = "2.2.0";

        src = fetchHex {
          pkg = "phoenix_pubsub";
          version = "${version}";
          sha256 = "adc313a5bf7136039f63cfd9668fde73bba0765e0614cba80c06ac9460ff3e96";
        };

        beamDeps = [ ];
      };

      phoenix_swoosh = buildMix rec {
        name = "phoenix_swoosh";
        version = "1.2.1";

        src = fetchHex {
          pkg = "phoenix_swoosh";
          version = "${version}";
          sha256 = "4000eeba3f9d7d1a6bf56d2bd56733d5cadf41a7f0d8ffe5bb67e7d667e204a2";
        };

        beamDeps = [
          finch
          hackney
          phoenix
          phoenix_html
          phoenix_view
          swoosh
        ];
      };

      phoenix_template = buildMix rec {
        name = "phoenix_template";
        version = "1.0.4";

        src = fetchHex {
          pkg = "phoenix_template";
          version = "${version}";
          sha256 = "2c0c81f0e5c6753faf5cca2f229c9709919aba34fab866d3bc05060c9c444206";
        };

        beamDeps = [ phoenix_html ];
      };

      phoenix_view = buildMix rec {
        name = "phoenix_view";
        version = "2.0.4";

        src = fetchHex {
          pkg = "phoenix_view";
          version = "${version}";
          sha256 = "4e992022ce14f31fe57335db27a28154afcc94e9983266835bb3040243eb620b";
        };

        beamDeps = [
          phoenix_html
          phoenix_template
        ];
      };

      pleroma_mfm_parser = buildMix rec {
        name = "pleroma_mfm_parser";
        version = "0.2.1";

        src = fetchHex {
          pkg = "pleroma_mfm_parser";
          version = "${version}";
          sha256 = "ec4845461da95d63ab3d592086d65114c45057a1f2d48d768f3def45b0d7696f";
        };

        beamDeps = [ ];
      };

      plug = buildMix rec {
        name = "plug";
        version = "1.20.3";

        src = fetchHex {
          pkg = "plug";
          version = "${version}";
          sha256 = "be266aee1b8536ef6409d58cf39a3121319f0ec47cfa1b24024485aa0e76ad76";
        };

        beamDeps = [
          mime
          plug_crypto
          telemetry
        ];
      };

      plug_cowboy = buildMix rec {
        name = "plug_cowboy";
        version = "2.9.0";

        src = fetchHex {
          pkg = "plug_cowboy";
          version = "${version}";
          sha256 = "2002bafba4f3a45b55a58e68d70211b153a7ed18d37edb1ceb6e96e7a92c422e";
        };

        beamDeps = [
          cowboy
          cowboy_telemetry
          plug
        ];
      };

      plug_crypto = buildMix rec {
        name = "plug_crypto";
        version = "2.2.1";

        src = fetchHex {
          pkg = "plug_crypto";
          version = "${version}";
          sha256 = "4417ccbd8f85e627321cd07d2ab9c4b621f1fd883b9905af241f9b4b780b94b6";
        };

        beamDeps = [ ];
      };

      plug_static_index_html = buildMix rec {
        name = "plug_static_index_html";
        version = "1.0.0";

        src = fetchHex {
          pkg = "plug_static_index_html";
          version = "${version}";
          sha256 = "79fd4fcf34d110605c26560cbae8f23c603ec4158c08298bd4360fdea90bb5cf";
        };

        beamDeps = [ plug ];
      };

      poison = buildMix rec {
        name = "poison";
        version = "3.1.0";

        src = fetchHex {
          pkg = "poison";
          version = "${version}";
          sha256 = "fec8660eb7733ee4117b85f55799fd3833eb769a6df71ccf8903e8dc5447cfce";
        };

        beamDeps = [ ];
      };

      poolboy = buildRebar3 rec {
        name = "poolboy";
        version = "1.5.2";

        src = fetchHex {
          pkg = "poolboy";
          version = "${version}";
          sha256 = "dad79704ce5440f3d5a3681c8590b9dc25d1a561e8f5a9c995281012860901e3";
        };

        beamDeps = [ ];
      };

      postgrex = buildMix rec {
        name = "postgrex";
        version = "0.22.4";

        src = fetchHex {
          pkg = "postgrex";
          version = "${version}";
          sha256 = "4aae45a2d60e35b04eea2602440be152fae332901f1fc7a60fc7cb7f0f9a9c5a";
        };

        beamDeps = [
          db_connection
          decimal
          jason
        ];
      };

      pot = buildRebar3 rec {
        name = "pot";
        version = "1.0.2";

        src = fetchHex {
          pkg = "pot";
          version = "${version}";
          sha256 = "78fe127f5a4f5f919d6ea5a2a671827bd53eb9d37e5b4128c0ad3df99856c2e0";
        };

        beamDeps = [ ];
      };

      prom_ex = buildMix rec {
        name = "prom_ex";
        version = "1.9.0";

        src = fetchHex {
          pkg = "prom_ex";
          version = "${version}";
          sha256 = "01f3d4f69ec93068219e686cc65e58a29c42bea5429a8ff4e2121f19db178ee6";
        };

        beamDeps = [
          ecto
          finch
          jason
          oban
          octo_fetch
          phoenix
          phoenix_live_view
          plug
          plug_cowboy
          telemetry
          telemetry_metrics
          telemetry_metrics_prometheus_core
          telemetry_poller
        ];
      };

      prometheus = buildMix rec {
        name = "prometheus";
        version = "4.10.0";

        src = fetchHex {
          pkg = "prometheus";
          version = "${version}";
          sha256 = "2a99bb6dce85e238c7236fde6b0064f9834dc420ddbd962aac4ea2a3c3d59384";
        };

        beamDeps = [ quantile_estimator ];
      };

      prometheus_ecto = buildMix rec {
        name = "prometheus_ecto";
        version = "1.4.3";

        src = fetchHex {
          pkg = "prometheus_ecto";
          version = "${version}";
          sha256 = "8d66289f77f913b37eda81fd287340c17e61a447549deb28efc254532b2bed82";
        };

        beamDeps = [
          ecto
          prometheus_ex
        ];
      };

      prometheus_plugs = buildMix rec {
        name = "prometheus_plugs";
        version = "1.1.5";

        src = fetchHex {
          pkg = "prometheus_plugs";
          version = "${version}";
          sha256 = "0273a6483ccb936d79ca19b0ab629aef0dba958697c94782bb728b920dfc6a79";
        };

        beamDeps = [
          accept
          plug
          prometheus_ex
        ];
      };

      quantile_estimator = buildRebar3 rec {
        name = "quantile_estimator";
        version = "0.2.1";

        src = fetchHex {
          pkg = "quantile_estimator";
          version = "${version}";
          sha256 = "282a8a323ca2a845c9e6f787d166348f776c1d4a41ede63046d72d422e3da946";
        };

        beamDeps = [ ];
      };

      quic = buildRebar3 rec {
        name = "quic";
        version = "2.1.3";

        src = fetchHex {
          pkg = "quic";
          version = "${version}";
          sha256 = "1520df50fc63093c0a4d209cb97056e132d06f0b8fd54c5cf933ddc0c0ea6fe2";
        };

        beamDeps = [ ];
      };

      ranch = buildRebar3 rec {
        name = "ranch";
        version = "2.2.1";

        src = fetchHex {
          pkg = "ranch";
          version = "${version}";
          sha256 = "55f05cce20ec2da1d90de5d5981afb93dbfc01325fc7e933189aa5c62f037c24";
        };

        beamDeps = [ ];
      };

      recon = buildMix rec {
        name = "recon";
        version = "2.5.6";

        src = fetchHex {
          pkg = "recon";
          version = "${version}";
          sha256 = "96c6799792d735cc0f0fd0f86267e9d351e63339cbe03df9d162010cefc26bb0";
        };

        beamDeps = [ ];
      };

      remote_ip = buildMix rec {
        name = "remote_ip";
        version = "1.2.0";

        src = fetchHex {
          pkg = "remote_ip";
          version = "${version}";
          sha256 = "2ff91de19c48149ce19ed230a81d377186e4412552a597d6a5137373e5877cb7";
        };

        beamDeps = [
          combine
          plug
        ];
      };

      sleeplocks = buildRebar3 rec {
        name = "sleeplocks";
        version = "1.1.3";

        src = fetchHex {
          pkg = "sleeplocks";
          version = "${version}";
          sha256 = "d3b3958552e6eb16f463921e70ae7c767519ef8f5be46d7696cc1ed649421321";
        };

        beamDeps = [ ];
      };

      ssl_verify_fun = buildRebar3 rec {
        name = "ssl_verify_fun";
        version = "1.1.9";

        src = fetchHex {
          pkg = "ssl_verify_fun";
          version = "${version}";
          sha256 = "19f24ad715ef6255d530b2f0db8b2d2191ae435b6527234e943f523e84ed0895";
        };

        beamDeps = [ ];
      };

      statistex = buildMix rec {
        name = "statistex";
        version = "1.1.0";

        src = fetchHex {
          pkg = "statistex";
          version = "${version}";
          sha256 = "f5950ea26ad43246ba2cce54324ac394a4e7408fdcf98b8e230f503a0cba9cf5";
        };

        beamDeps = [ ];
      };

      sweet_xml = buildMix rec {
        name = "sweet_xml";
        version = "0.7.5";

        src = fetchHex {
          pkg = "sweet_xml";
          version = "${version}";
          sha256 = "193b28a9b12891cae351d81a0cead165ffe67df1b73fe5866d10629f4faefb12";
        };

        beamDeps = [ ];
      };

      swoosh = buildMix rec {
        name = "swoosh";
        version = "1.28.0";

        src = fetchHex {
          pkg = "swoosh";
          version = "${version}";
          sha256 = "bb5c0b7c988beb53786254a61580597fe1017a652039061ee2b4c28b5097b10e";
        };

        beamDeps = [
          bandit
          cowboy
          ex_aws
          finch
          gen_smtp
          hackney
          idna
          jason
          mail
          mime
          mua
          multipart
          plug
          plug_cowboy
          telemetry
        ];
      };

      table_rex = buildMix rec {
        name = "table_rex";
        version = "4.1.0";

        src = fetchHex {
          pkg = "table_rex";
          version = "${version}";
          sha256 = "95932701df195d43bc2d1c6531178fc8338aa8f38c80f098504d529c43bc2601";
        };

        beamDeps = [ ];
      };

      telemetry = buildRebar3 rec {
        name = "telemetry";
        version = "1.0.0";

        src = fetchHex {
          pkg = "telemetry";
          version = "${version}";
          sha256 = "73bc09fa59b4a0284efb4624335583c528e07ec9ae76aca96ea0673850aec57a";
        };

        beamDeps = [ ];
      };

      telemetry_metrics = buildMix rec {
        name = "telemetry_metrics";
        version = "0.6.2";

        src = fetchHex {
          pkg = "telemetry_metrics";
          version = "${version}";
          sha256 = "9b43db0dc33863930b9ef9d27137e78974756f5f198cae18409970ed6fa5b561";
        };

        beamDeps = [ telemetry ];
      };

      telemetry_metrics_prometheus_core = buildMix rec {
        name = "telemetry_metrics_prometheus_core";
        version = "1.2.1";

        src = fetchHex {
          pkg = "telemetry_metrics_prometheus_core";
          version = "${version}";
          sha256 = "5e2c599da4983c4f88a33e9571f1458bf98b0cf6ba930f1dc3a6e8cf45d5afb6";
        };

        beamDeps = [
          telemetry
          telemetry_metrics
        ];
      };

      telemetry_poller = buildRebar3 rec {
        name = "telemetry_poller";
        version = "1.3.0";

        src = fetchHex {
          pkg = "telemetry_poller";
          version = "${version}";
          sha256 = "51f18bed7128544a50f75897db9974436ea9bfba560420b646af27a9a9b35211";
        };

        beamDeps = [ telemetry ];
      };

      tesla = buildMix rec {
        name = "tesla";
        version = "1.20.0";

        src = fetchHex {
          pkg = "tesla";
          version = "${version}";
          sha256 = "3ecb41cb458772332752c3acdfe983e23abb991f5a43cfd69a64e9ea3f4b0061";
        };

        beamDeps = [
          castore
          finch
          gun
          hackney
          jason
          mime
          mint
          mox
          poison
          telemetry
        ];
      };

      thousand_island = buildMix rec {
        name = "thousand_island";
        version = "1.6.0";

        src = fetchHex {
          pkg = "thousand_island";
          version = "${version}";
          sha256 = "4d4720470f091fc21a1311777c2ac66916c43621bffc068590c9f9bb3cd057a3";
        };

        beamDeps = [ telemetry ];
      };

      timex = buildMix rec {
        name = "timex";
        version = "3.7.7";

        src = fetchHex {
          pkg = "timex";
          version = "${version}";
          sha256 = "0ec4b09f25fe311321f9fc04144a7e3affe48eb29481d7a5583849b6c4dfa0a7";
        };

        beamDeps = [
          combine
          gettext
          tzdata
        ];
      };

      trailing_format_plug = buildMix rec {
        name = "trailing_format_plug";
        version = "0.0.7";

        src = fetchHex {
          pkg = "trailing_format_plug";
          version = "${version}";
          sha256 = "bd4fde4c15f3e993a999e019d64347489b91b7a9096af68b2bdadd192afa693f";
        };

        beamDeps = [ plug ];
      };

      tzdata = buildMix rec {
        name = "tzdata";
        version = "1.0.5";

        src = fetchHex {
          pkg = "tzdata";
          version = "${version}";
          sha256 = "55519aa2a99e5d2095c1e61cc74c9be69688f8ab75c27da724eb8279ff402a5a";
        };

        beamDeps = [ hackney ];
      };

      ueberauth = buildMix rec {
        name = "ueberauth";
        version = "0.10.8";

        src = fetchHex {
          pkg = "ueberauth";
          version = "${version}";
          sha256 = "f2d3172e52821375bccb8460e5fa5cb91cfd60b19b636b6e57e9759b6f8c10c1";
        };

        beamDeps = [ plug ];
      };

      unicode_util_compat = buildRebar3 rec {
        name = "unicode_util_compat";
        version = "0.7.1";

        src = fetchHex {
          pkg = "unicode_util_compat";
          version = "${version}";
          sha256 = "b3a917854ce3ae233619744ad1e0102e05673136776fb2fa76234f3e03b23642";
        };

        beamDeps = [ ];
      };

      unsafe = buildMix rec {
        name = "unsafe";
        version = "1.0.2";

        src = fetchHex {
          pkg = "unsafe";
          version = "${version}";
          sha256 = "b485231683c3ab01a9cd44cb4a79f152c6f3bb87358439c6f68791b85c2df675";
        };

        beamDeps = [ ];
      };

      vix = buildMix rec {
        name = "vix";
        version = "0.36.0";

        src = fetchHex {
          pkg = "vix";
          version = "${version}";
          sha256 = "92f912b4e90c453f92942742105bcdb367ad53406759da251bd2e587e33f4134";
        };

        beamDeps = [
          cc_precompiler
          elixir_make
        ];
      };

      web_push_encryption = buildMix rec {
        name = "web_push_encryption";
        version = "0.3.1";

        src = fetchHex {
          pkg = "web_push_encryption";
          version = "${version}";
          sha256 = "4f82b2e57622fb9337559058e8797cb0df7e7c9790793bdc4e40bc895f70e2a2";
        };

        beamDeps = [
          httpoison
          jose
        ];
      };

      websock = buildMix rec {
        name = "websock";
        version = "0.5.3";

        src = fetchHex {
          pkg = "websock";
          version = "${version}";
          sha256 = "6105453d7fac22c712ad66fab1d45abdf049868f253cf719b625151460b8b453";
        };

        beamDeps = [ ];
      };

      websock_adapter = buildMix rec {
        name = "websock_adapter";
        version = "0.5.9";

        src = fetchHex {
          pkg = "websock_adapter";
          version = "${version}";
          sha256 = "5534d5c9adad3c18a0f58a9371220d75a803bf0b9a3d87e6fe072faaeed76a08";
        };

        beamDeps = [
          bandit
          plug
          plug_cowboy
          websock
        ];
      };

      websockex = buildMix rec {
        name = "websockex";
        version = "0.4.3";

        src = fetchHex {
          pkg = "websockex";
          version = "${version}";
          sha256 = "95f2e7072b85a3a4cc385602d42115b73ce0b74a9121d0d6dbbf557645ac53e4";
        };

        beamDeps = [ ];
      };

      webtransport = buildRebar3 rec {
        name = "webtransport";
        version = "0.4.8";

        src = fetchHex {
          pkg = "webtransport";
          version = "${version}";
          sha256 = "08477a2195ccbf944da0b78f85dc4e6ee4498790e3dd7fe84ee7a245938e1b26";
        };

        beamDeps = [
          h2
          quic
        ];
      };

      yamerl = buildRebar3 rec {
        name = "yamerl";
        version = "0.10.0";

        src = fetchHex {
          pkg = "yamerl";
          version = "${version}";
          sha256 = "346adb2963f1051dc837a2364e4acf6eb7d80097c0f53cbdc3046ec8ec4b4e6e";
        };

        beamDeps = [ ];
      };

      yaml_elixir = buildMix rec {
        name = "yaml_elixir";
        version = "2.12.2";

        src = fetchHex {
          pkg = "yaml_elixir";
          version = "${version}";
          sha256 = "e7c1b10122f973e6558462d51c39026ba0e14afbc6745318e990ea82cfe9e159";
        };

        beamDeps = [ yamerl ];
      };
    };
in
self

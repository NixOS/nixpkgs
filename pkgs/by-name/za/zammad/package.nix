{
  stdenvNoCC,
  lib,
  nixosTests,
  fetchFromGitHub,
  fetchpatch,
  applyPatches,
  bashNonInteractive,
  bundlerEnv,
  callPackage,
  procps,
  ruby,
  postgresql,
  jq,
  moreutils,
  nodejs,
  pnpm_12,
  fetchPnpmDeps,
  pnpmConfigHook,
  cacert,
  valkey,
  bash,
  dataDir ? "/var/lib/zammad",
}:

let
  pname = "zammad";
  version = "7.3.1";

  src = applyPatches {
    src = fetchFromGitHub (lib.importJSON ./source.json);
    patches = [
      ./fix-sendmail-location.diff
    ];

    postPatch = ''
      sed -i -e "s|ruby '3.4.[0-9]\+'|ruby '${ruby.version}'|" Gemfile
      sed -i -e "s|ruby 3.4.[0-9]\+p[0-9]\+|ruby ${ruby.version}|" Gemfile.lock
      sed -i -e "s|3.4.[0-9]\+|${ruby.version}|" .ruby-version
      ${jq}/bin/jq '. += {name: "Zammad", version: "${version}"}' package.json | ${moreutils}/bin/sponge package.json

      # tmp/ is a symlink into the data directory. Resolve it, otherwise the
      # gpg-agent socket path below the nix store exceeds the 108 byte limit
      # for unix sockets and the agent fails to start.
      substituteInPlace lib/secure_mailing/pgp/tool/exec.rb \
        --replace-fail "Rails.root.join('tmp')" "File.realpath(Rails.root.join('tmp'))"
    '';
  };

  rubyEnv = bundlerEnv {
    name = "zammad-gems-${version}";
    inherit version;

    # Which ruby version to select:
    #   https://docs.zammad.org/en/latest/prerequisites/software.html#ruby-programming-language
    inherit ruby;

    gemdir = src;
    gemset = ./gemset.nix;
    groups = [
      "assets"
      "unicorn" # server
      "test"
      "mysql"
      "puma"
      "development"
      "postgres" # database
    ];
  };

in
stdenvNoCC.mkDerivation {
  inherit pname version src;

  buildInputs = [
    bashNonInteractive
    rubyEnv
    rubyEnv.wrappedRuby
    rubyEnv.bundler
  ];

  nativeBuildInputs = [
    valkey
    postgresql
    pnpmConfigHook
    pnpm_12
    nodejs
    procps
    cacert
    bash
  ];

  strictDeps = true;

  env.RAILS_ENV = "production";

  pnpmDeps = fetchPnpmDeps {
    inherit pname src;
    pnpm = pnpm_12;

    fetcherVersion = 4;
    hash = "sha256-1sNzFzmpAL99KvWsmgncYz0qFWdzCuLZB7I3QHtil9E=";
  };

  buildPhase = ''
    runHook preBuild

    mkdir redis-work
    pushd redis-work
    redis-server &
    REDIS_PID=$!
    popd

    mkdir postgres-work
    initdb -D postgres-work --encoding=utf8
    pg_ctl start -D postgres-work -o "-k $PWD/postgres-work -h '''"
    createuser -h $PWD/postgres-work zammad -R -S
    createdb -h $PWD/postgres-work --encoding=utf8 --owner=zammad zammad

    ${rubyEnv}/bin/rake DATABASE_URL="postgresql:///zammad?host=$PWD/postgres-work" assets:precompile

    kill $REDIS_PID
    pg_ctl stop -D postgres-work -m immediate
    rm -r redis-work postgres-work
    bash ./script/build/cleanup.sh

    runHook postBuild
  '';

  installPhase = ''
    runHook preInstall

    cp -R . $out
    rm -rf $out/config/database.yml $out/config/secrets.yml $out/tmp $out/log
    # dataDir will be set in the module, and the package gets overridden there
    ln -s ${dataDir}/config/database.yml $out/config/database.yml
    ln -s ${dataDir}/config/secrets.yml $out/config/secrets.yml
    ln -s ${dataDir}/log $out/log
    ln -s ${dataDir}/storage $out/storage
    ln -s ${dataDir}/tmp $out/tmp

    runHook postInstall
  '';

  passthru = {
    inherit rubyEnv;
    updateScript = [
      "${callPackage ./update.nix { }}/bin/update.sh"
      pname
      (toString ./.)
    ];
    tests = {
      inherit (nixosTests) zammad;
    };
  };

  __structuredAttrs = true;

  meta = {
    changelog = "https://zammad.com/en/product/releases/${
      lib.replaceString "." "-" (lib.removeSuffix ".0" version)
    }";
    description = "Web-based, open source user support/ticketing solution";
    homepage = "https://zammad.org";
    license = lib.licenses.agpl3Plus;
    platforms = [
      "x86_64-linux"
      "aarch64-linux"
    ];
    maintainers = with lib.maintainers; [
      taeer
      netali
      meenzen
    ];
  };
}

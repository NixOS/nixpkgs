{
  stdenv,
  lib,
  fetchFromGitHub,
  bundlerEnv,
  nixosTests,
  ruby_4_0,
  pdfium,
  leptonica,
  makeWrapper,
  fetchYarnDeps,
  yarn,
  yarnConfigHook,
  nodejs,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "docuseal";
  version = "3.2.0";

  src = fetchFromGitHub {
    owner = "docusealco";
    repo = "docuseal";
    tag = finalAttrs.version;
    hash = "sha256-yWy5mRrNHMZPimIPIVKyCXQDw5JlEhdgNZjOQ7mq8mY=";
    # https://github.com/docusealco/docuseal/issues/505#issuecomment-3153802333
    postFetch = "rm $out/db/schema.rb";
  };

  rubyEnv = bundlerEnv {
    name = "docuseal-gems";
    ruby = ruby_4_0;
    gemdir = ./.;
  };

  docusealWeb = stdenv.mkDerivation {
    pname = "docuseal-web";
    inherit (finalAttrs)
      version
      src
      meta
      ;

    offlineCache = fetchYarnDeps {
      inherit (finalAttrs) src;
      hash = "sha256-62nI/QUzlpI1VyZ6PWPz2kSp4S2GUIQDaf4jUwzyj24=";
    };

    nativeBuildInputs = [
      yarn
      yarnConfigHook
      nodejs
      finalAttrs.rubyEnv
    ];

    strictDeps = true;

    RAILS_ENV = "production";
    NODE_ENV = "production";

    # no idea how to patch ./bin/shakapacker. instead we execute the two bundle exec commands manually
    buildPhase = ''
      runHook preBuild

      export HOME=$(mktemp -d)

      bundle exec rails assets:precompile
      bundle exec rails shakapacker:compile

      runHook postBuild
    '';

    installPhase = ''
      runHook preInstall

      cp -r public/packs $out

      runHook postInstall
    '';

    __structuredAttrs = true;
  };

  buildInputs = [ finalAttrs.rubyEnv ];
  propagatedBuildInputs = [ finalAttrs.rubyEnv.wrappedRuby ];
  nativeBuildInputs = [
    makeWrapper
  ];

  env = {
    RAILS_ENV = "production";
    BUNDLE_WITHOUT = "development:test";
  };

  installPhase = ''
    runHook preInstall

    mkdir -p $out/public/packs
    cp -r ./* $out
    cp -r ${finalAttrs.docusealWeb}/* $out/public/packs

    ${finalAttrs.rubyEnv}/bin/bundle exec bootsnap precompile --gemfile app/ lib/

    runHook postInstall
  '';

  # create empty folder which are needed, but never used
  postInstall = ''
    chmod +w $out/tmp/
    mkdir -p $out/tmp/{cache,sockets}
  '';

  postFixup = ''
    wrapProgram $out/bin/rails \
      --prefix LD_LIBRARY_PATH : "${
        lib.makeLibraryPath [
          pdfium
          leptonica
        ]
      }"
  '';

  passthru = {
    tests = {
      inherit (nixosTests) docuseal-psql docuseal-sqlite;
    };
    updateScript = ./update.sh;
  };

  meta = {
    description = "Open source tool for creating, filling and signing digital documents";
    homepage = "https://www.docuseal.co/";
    license = lib.licenses.agpl3Only;
    maintainers = with lib.maintainers; [ stunkymonkey ];
    platforms = lib.platforms.unix;
    broken = stdenv.hostPlatform.isDarwin;
  };
})

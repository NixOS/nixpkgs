{
  lib,
  maven,
  fetchFromGitHub,
  jdk_headless,
  makeWrapper,
  coreutils,
  gawk,
  gnugrep,
  gnused,
  procps,
}:

maven.buildMavenPackage rec {
  pname = "openfire";
  version = "5.1.2";

  src = fetchFromGitHub {
    owner = "igniterealtime";
    repo = "Openfire";
    tag = "v${version}";
    hash = "sha256-QeTEYF0PEoE7Er18/oHGLUDoMGxRT3EnQip+8iRtkAQ=";
  };

  mvnJdk = jdk_headless;
  mvnHash = "sha256-7eOzOFoTdQdu1VvswfBW5fFLPYbTQsxijIKLAAev4ag=";

  # The tests of the distribution need a database and network access.
  mvnParameters = "-Dmaven.test.skip";

  nativeBuildInputs = [ makeWrapper ];

  # `openfirectl` sets a PATH of the file system hierarchy, where the tools it calls are not;
  # it gets the ones it uses instead. The wrappers below cannot do this, since the script
  # overwrites their PATH.
  postPatch = ''
    substituteInPlace distribution/src/bin/openfirectl \
      --replace-fail 'PATH="/sbin:/bin:/usr/bin:/usr/sbin"' \
      'PATH="${
        lib.makeBinPath [
          coreutils
          gnugrep
          gnused
          gawk
          procps
        ]
      }"'
  '';

  installPhase = ''
    runHook preInstall

    mkdir -p $out/{bin,opt}

    cp -R ./distribution/target/distribution-base/* $out/opt

    # `openfire.sh` calls `id`, `uname`, `ls`, `grep` and `sed` by name and keeps the PATH it
    # is given, so the wrappers provide them.
    for file in openfire.sh openfirectl; do
      wrapProgram $out/opt/bin/$file \
        --set JAVA_HOME ${jdk_headless.home} \
        --prefix PATH : ${
          lib.makeBinPath [
            coreutils
            gnugrep
            gnused
          ]
        }
      install -Dm555 $out/opt/bin/$file -t $out/bin
    done

    runHook postInstall
  '';

  meta = {
    description = "XMPP server";
    homepage = "https://github.com/igniterealtime/Openfire";
    changelog = "https://github.com/igniterealtime/Openfire/releases/tag/v${version}";
    license = lib.licenses.asl20;
    mainProgram = "openfire.sh";
    platforms = lib.platforms.all;
    teams = with lib.teams; [ ngi ];
  };
}

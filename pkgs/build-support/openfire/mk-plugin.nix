# Builds an Openfire plugin from its own Maven project.
#
# The tree of the server does not contain its plugins: each one is a separate project whose
# parent POM is published in `https://igniterealtime.org/archiva/repository/maven/`, and whose
# `openfire-plugin-assembly` output is the jar the server loads. It is installed into
# `$out/opt/plugins`, which is the layout the server reads and the module links.
{
  lib,
  maven,
  fetchFromGitHub,
  jdk_headless,
  runCommandLocal,
  unzip,
  gnused,
}:
{
  pname,
  owner,
  repo,
  version,
  srcHash,
  mvnHash,
  # Name of the jar inside the plugin assembly, as the server expects it.
  jarName,
  # Lowest version of the server the plugin works with, as its descriptor declares it. Declared
  # here so that a configuration can refuse the plugin without building it; the test below
  # checks the value against the jar.
  minServerVersion,
  meta,
}:
maven.buildMavenPackage (finalAttrs: {
  inherit pname version;

  src = fetchFromGitHub {
    inherit owner repo;
    tag = "v${version}";
    hash = srcHash;
  };

  mvnJdk = jdk_headless;
  inherit mvnHash;

  # The tests of a plugin need a running Openfire server.
  mvnParameters = "-Dmaven.test.skip";

  installPhase = ''
    runHook preInstall

    install -Dm644 target/*openfire-plugin-assembly.jar $out/opt/plugins/${jarName}.jar

    runHook postInstall
  '';

  passthru = {
    inherit minServerVersion;

    # The descriptor is the part of the jar that the build of the plugin produces, so it pins
    # the artifact to the source: a tag that does not match the versions it advertises, or an
    # assembly that is not the plugin, is caught without a running server.
    tests.descriptor =
      runCommandLocal "${pname}-descriptor-test"
        {
          nativeBuildInputs = [
            unzip
            gnused
          ];
        }
        ''
          if ! descriptor="$(unzip -p ${finalAttrs.finalPackage}/opt/plugins/${jarName}.jar plugin.xml)"; then
            echo "the jar has no plugin.xml descriptor"
            exit 1
          fi

          declared="$(printf '%s' "$descriptor" | sed -n 's|.*<version>\(.*\)</version>.*|\1|p' | head --lines=1)"
          if [ "$declared" != "${version}" ]; then
            echo "the descriptor declares version '$declared' instead of '${version}'"
            exit 1
          fi

          minimum="$(printf '%s' "$descriptor" | sed -n 's|.*<minServerVersion>\(.*\)</minServerVersion>.*|\1|p' | head --lines=1)"
          if [ "$minimum" != "${minServerVersion}" ]; then
            echo "the descriptor declares '$minimum' as its minimum server version, not '${minServerVersion}'"
            exit 1
          fi

          touch $out
        '';
  };

  meta = {
    platforms = lib.platforms.all;
    sourceProvenance = with lib.sourceTypes; [ fromSource ];
    teams = with lib.teams; [ ngi ];
  }
  // meta;
})

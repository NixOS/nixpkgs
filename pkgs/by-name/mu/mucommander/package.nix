{
  lib,
  stdenv,
  fetchFromGitHub,
  gradle_8,
  makeWrapper,
  jdk,
  gsettings-desktop-schemas,
}:
let
  # "Deprecated Gradle features were used in this build, making it incompatible with Gradle 9.0."
  gradle = gradle_8;
in
stdenv.mkDerivation (finalAttrs: {
  pname = "mucommander";
  version = "1.5.2-1";

  src = fetchFromGitHub {
    owner = "mucommander";
    repo = "mucommander";
    rev = finalAttrs.version;
    sha256 = "sha256-J1paBXlAGe2eKMg4wvaXTzMIiSMFIJ1XIAaKrfOwQLc=";
  };

  postPatch = ''
    # there is no .git anyway
    substituteInPlace build.gradle \
      --replace "git = grgit.open(dir: project.rootDir)" "" \
      --replace "revision = git.head().id" "revision = '${finalAttrs.version}'"
  ''
  + lib.optionalString stdenv.hostPlatform.isDarwin ''
    # macAppBundle requires /usr/libexec/java_home (unavailable in sandbox)
    substituteInPlace build.gradle \
      --replace-fail "apply plugin: 'edu.sc.seis.macAppBundle'" ""
    sed -i '/^macAppBundle {/,/^}/d' build.gradle
    sed -i '/^copyToResourcesJava\.dependsOn/,/^}/d' build.gradle
  '';

  nativeBuildInputs = [
    gradle
    makeWrapper
  ];

  mitmCache = gradle.fetchDeps {
    inherit (finalAttrs) pname;
    data = ./deps.json;
  };

  __darwinAllowLocalNetworking = true;

  # Fix Gradle daemon connection inside the Darwin sandbox
  env = lib.optionalAttrs stdenv.hostPlatform.isDarwin {
    JAVA_TOOL_OPTIONS = "-Djava.net.preferIPv4Stack=true";
  };

  gradleBuildTask = "tgz";

  installPhase = ''
    mkdir -p $out/share/mucommander
    tar xvf build/distributions/mucommander-*.tgz --directory=$out/share/mucommander

    makeWrapper $out/share/mucommander/mucommander.sh $out/bin/mucommander \
      --prefix XDG_DATA_DIRS : ${gsettings-desktop-schemas}/share/gsettings-schemas/${gsettings-desktop-schemas.name} \
      --set JAVA_HOME ${jdk}
  '';

  meta = {
    homepage = "https://www.mucommander.com/";
    description = "Cross-platform file manager";
    license = lib.licenses.gpl3;
    maintainers = with lib.maintainers; [ jiegec ];
    platforms = lib.platforms.all;
    mainProgram = "mucommander";
  };
})

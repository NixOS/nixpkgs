{
  lib,
  stdenv,
  fetchFromGitHub,

  # native
  cmake,
  ruby,

  # buildInputs
  gz-cmake,

  # tests
  ctestCheckHook,
  versionCheckHook,

  # passthru
  nix-update-script,
  testers,
}:
stdenv.mkDerivation (finalAttrs: {
  pname = "gz-tools";
  version = "2.0.4";

  src = fetchFromGitHub {
    owner = "gazebosim";
    repo = "gz-tools";
    tag = "gz-tools${lib.versions.major finalAttrs.version}_${finalAttrs.version}";
    hash = "sha256-WVeZg7Wreqz0eScbrgELEAsmpfr1Dy7HogZFjGEht/I=";
  };

  __structuredAttrs = true;

  strictDeps = true;

  postPatch = ''
    patchShebangs src/gz.in
  '';

  nativeBuildInputs = [
    cmake
    ruby
  ];

  buildInputs = [
    gz-cmake
  ];

  doCheck = true;

  nativeCheckInputs = [
    ctestCheckHook
    versionCheckHook
  ];

  passthru = {
    updateScript = nix-update-script {
      attrPath = "gz-tools";
    };
    tests = {
      smoke = testers.runCommand {
        name = "gz-tools-smoke-test";
        nativeBuildInputs = [ finalAttrs.finalPackage ];
        script = ''
          mkdir -p conf
          cat > conf/test.yaml <<'YAML'
          format: 1.0.0
          library_name: test
          library_version: 1.0.0
          library_path: /dev/null
          commands:
              - testcmd   : Test command
          YAML
          export GZ_CONFIG_PATH="$PWD/conf"

          gz --commands | grep -F "testcmd"
          gz help | grep -F "testcmd"
          gz help | grep -F "Use 'gz help <command>'"
          touch $out
        '';
      };
    };
  };

  meta = {
    changelog = "https://github.com/gazebosim/gz-tools/blob/${finalAttrs.src.tag}/Changelog.md";
    description = "Gazebo Sim tools collection";
    homepage = "https://gazebosim.org/";
    downloadPage = "https://github.com/gazebosim/gz-tools";
    license = lib.licenses.asl20;
    maintainers = with lib.maintainers; [ guelakais ];
    platforms = lib.platforms.all;
    mainProgram = "gz";
  };
})

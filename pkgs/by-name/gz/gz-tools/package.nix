{
  lib,
  stdenv,
  fetchFromGitHub,

  # native
  cmake,
  ruby,

  # buildInputs
  gz-cmake,
  pkg-config,
  makeWrapper,

  # tests
  ctestCheckHook,
  versionCheckHook,

  # passthru
  nix-update-script,
  replaceVarsWith,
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

  postPatch = ''
    patchShebangs src/gz.in
  '';

  nativeBuildInputs = [
    cmake
    ruby
  ];

  buildInputs = [
    gz-cmake
    pkg-config
    makeWrapper
  ];

  postInstall = ''
    wrapProgram $out/bin/gz --prefix PATH : ${lib.makeBinPath [ ruby ]}
  '';

  doCheck = true;
  nativeCheckInputs = [
    ctestCheckHook
  ];

  doInstallCheck = true;
  nativeInstallCheckInputs = [
    versionCheckHook
  ];

  env = {
    # `gz` globs `$GZ_CONFIG_PATH/*.yaml`, so this has to be a directory.
    GZ_CONFIG_PATH = replaceVarsWith {
      name = "test.yaml";
      dir = ".";
      src = ./test.yml;
      replacements = {
        inherit (finalAttrs) version;
      };
    };
  };

  versionCheckProgramArg = "--help";
  versionCheckKeepEnvironment = "GZ_CONFIG_PATH";

  passthru = {
    updateScript = nix-update-script {
      extraArgs = [
        "--version-regex"
        ''gz-tools${lib.versions.major finalAttrs.version}_([\d\.]+)''
      ];
    };
    testPlugin =
      pkg: cmd:
      testers.runCommand {
        name = "${pkg.pname}-gz-plugin-test";
        nativeBuildInputs = [
          finalAttrs.finalPackage
          pkg
        ];
        script = ''
          gz ${cmd} --version
          gz help | grep -Fw "${cmd}"
          touch $out
        '';
      };
    tests = {
      smoke = testers.runCommand {
        name = "gz-tools-smoke-test";
        nativeBuildInputs = [ finalAttrs.finalPackage ];
        inherit (finalAttrs) env;
        script = ''
          gz --commands | grep -F "testcmd"
          gz help | grep -F "testcmd"
          gz help | grep -F "Use 'gz help <command>'"
          touch $out
        '';
      };
    };
  };

  setupHook = ./setup-hook.sh;

  __structuredAttrs = true;
  strictDeps = true;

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

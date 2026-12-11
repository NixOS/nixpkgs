{
  lib,
  buildNpmPackage,
  fetchFromGitHub,
  nixosTests,
}:

buildNpmPackage rec {
  pname = "zwave-js-ui";
<<<<<<< HEAD
<<<<<<< HEAD
  version = "11.27.1";
=======
<<<<<<< HEAD
  version = "11.27.1";
=======
  version = "11.27.3";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
  version = "11.27.3";
=======
  version = "11.27.1";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)

  src = fetchFromGitHub {
    owner = "zwave-js";
    repo = "zwave-js-ui";
    tag = "v${version}";
<<<<<<< HEAD
<<<<<<< HEAD
    hash = "sha256-bzjtrs4lk9z9SKskIhB+j7lPxsI0QChG65s/WDMMDbc=";
  };
  npmDepsHash = "sha256-2p5K2bXizIj+Nm5FljDOWSfL2YUe4fl/FXDbuaHcLb4=";
=======
<<<<<<< HEAD
    hash = "sha256-bzjtrs4lk9z9SKskIhB+j7lPxsI0QChG65s/WDMMDbc=";
  };
  npmDepsHash = "sha256-2p5K2bXizIj+Nm5FljDOWSfL2YUe4fl/FXDbuaHcLb4=";
=======
    hash = "sha256-kQ9aAus5ciBKh8ODvnrGdsbE0FVr4h59axH2YnNEz7g=";
  };
  npmDepsHash = "sha256-0orZlSdTBwpeWXcu3FMo7XWACcDF3rv14AI6X6AgJWo=";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
    hash = "sha256-kQ9aAus5ciBKh8ODvnrGdsbE0FVr4h59axH2YnNEz7g=";
  };
  npmDepsHash = "sha256-0orZlSdTBwpeWXcu3FMo7XWACcDF3rv14AI6X6AgJWo=";
=======
    hash = "sha256-bzjtrs4lk9z9SKskIhB+j7lPxsI0QChG65s/WDMMDbc=";
  };
  npmDepsHash = "sha256-2p5K2bXizIj+Nm5FljDOWSfL2YUe4fl/FXDbuaHcLb4=";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)

  passthru.tests.zwave-js-ui = nixosTests.zwave-js-ui;

  meta = {
    description = "Full featured Z-Wave Control Panel and MQTT Gateway";
    homepage = "https://zwave-js.github.io/zwave-js-ui/";
    license = lib.licenses.mit;
    downloadPage = "https://github.com/zwave-js/zwave-js-ui/releases";
    changelog = "https://github.com/zwave-js/zwave-js-ui/blob/v${version}/CHANGELOG.md";
    mainProgram = "zwave-js-ui";
    maintainers = with lib.maintainers; [ cdombroski ];
  };
}

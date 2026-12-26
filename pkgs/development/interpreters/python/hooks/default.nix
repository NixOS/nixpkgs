self: dontUse:
with self;

let
  inherit (python) pythonOnBuildForHost;
  inherit (pkgs) runCommand;
  pythonInterpreter = pythonOnBuildForHost.interpreter;
  pythonSitePackages = python.sitePackages;
  pythonCheckInterpreter = python.interpreter;
  setuppy = ../run_setup.py;
in
{
  makePythonHook =
    let
      defaultArgs = {
        passthru.provides.setupHook = true;
      };
    in
    args: pkgs.makeSetupHook (lib.recursiveUpdate defaultArgs args);

  condaInstallHook = callPackage (
    {
      makePythonHook,
      gnutar,
      lbzip2,
    }:
    makePythonHook {
      name = "conda-install-hook";
      propagatedBuildInputs = [
        gnutar
        lbzip2
      ];
      substitutions = {
        inherit pythonSitePackages;
      };
    } ./conda-install-hook.sh
  ) { };

  condaUnpackHook = callPackage (
    { makePythonHook }:
    makePythonHook {
      name = "conda-unpack-hook";
    } ./conda-unpack-hook.sh
  ) { };

  eggBuildHook = callPackage (
    { makePythonHook }:
    makePythonHook {
      name = "egg-build-hook.sh";
    } ./egg-build-hook.sh
  ) { };

  eggInstallHook = callPackage (
    { makePythonHook, setuptools }:
    makePythonHook {
      name = "egg-install-hook.sh";
      propagatedBuildInputs = [ setuptools ];
      substitutions = {
        inherit pythonInterpreter pythonSitePackages;
      };
    } ./egg-install-hook.sh
  ) { };

  eggUnpackHook = callPackage (
    { makePythonHook }:
    makePythonHook {
      name = "egg-unpack-hook.sh";
    } ./egg-unpack-hook.sh
  ) { };

  pipBuildHook = callPackage (
    {
      makePythonHook,
      pip,
      wheel,
    }:
    makePythonHook {
      name = "pip-build-hook.sh";
      propagatedBuildInputs = [
        pip
        wheel
      ];
      substitutions = {
        inherit pythonInterpreter pythonSitePackages;
      };
    } ./pip-build-hook.sh
  ) { };

  pypaBuildHook =
    callPackage
      (
        {
          makePythonHook,
          build,
          wheel,
        }:
        makePythonHook {
          name = "pypa-build-hook.sh";
          propagatedBuildInputs = [ wheel ];
          substitutions = {
            inherit build;
          };
          # A test to ensure that this hook never propagates any of its dependencies
          #   into the build environment.
          # This prevents false positive alerts raised by catchConflictsHook.
          # Such conflicts don't happen within the standard nixpkgs python package
          #   set, but in downstream projects that build packages depending on other
          #   versions of this hook's dependencies.
          passthru.tests = callPackage ./pypa-build-hook-test.nix {
            inherit pythonOnBuildForHost;
          };
        } ./pypa-build-hook.sh
      )
      {
        inherit (pythonOnBuildForHost.pkgs) build;
      };

  pipInstallHook = callPackage (
    { makePythonHook, pip }:
    makePythonHook {
      name = "pip-install-hook";
      propagatedBuildInputs = [ pip ];
      substitutions = {
        inherit pythonInterpreter pythonSitePackages;
      };
    } ./pip-install-hook.sh
  ) { };

  pypaInstallHook =
    callPackage
      (
        { makePythonHook, installer }:
        makePythonHook {
          name = "pypa-install-hook";
          propagatedBuildInputs = [ installer ];
          substitutions = {
            inherit pythonInterpreter pythonSitePackages;
            python = python.interpreter;
          };
        } ./pypa-install-hook.sh
      )
      {
        inherit (pythonOnBuildForHost.pkgs) installer;
      };

  pyprojectVersionPatchHook = callPackage (
    { makePythonHook }:
    makePythonHook {
      name = "pyproject-version-patch-hook.sh";
      substitutions = {
        pythonInterpreter =
          (pythonOnBuildForHost.withPackages (ps: [
            ps.packaging
            ps.tomlkit
          ])).interpreter;
        script = ./pyproject-version-patch-hook.py;
      };
      meta = {
        maintainers = [ lib.maintainers.dotlambda ];
      };
    } ./pyproject-version-patch-hook.sh
  ) { };

  pytestCheckHook = callPackage (
    {
      makePythonHook,
      pytest,
      # For package tests
      testers,
      objprint,
    }:
    makePythonHook {
      name = "pytest-check-hook";
      propagatedBuildInputs = [ pytest ];
      substitutions = {
        inherit pythonCheckInterpreter;
      };
      passthru = {
        tests = {
          basic = objprint.overridePythonAttrs (previousPythonAttrs: {
            pname = "test-pytestCheckHook-basic-${previousPythonAttrs.pname}";
          });
          disabledTests = objprint.overridePythonAttrs (previousPythonAttrs: {
            pname = "test-pytestCheckHook-disabledTests-${previousPythonAttrs.pname}";
            disabledTests = [
              "test_print"
            ]
            ++ previousPythonAttrs.disabledTests or [ ];
          });
          disabledTests-expression = objprint.overridePythonAttrs (previousPythonAttrs: {
            __structuredAttrs = true;
            pname = "test-pytestCheckHook-disabledTests-expression-${previousPythonAttrs.pname}";
            disabledTests = [
              "TestBasic and test_print"
              "test_str"
            ]
            ++ previousPythonAttrs.disabledTests or [ ];
          });
          disabledTestPaths = objprint.overridePythonAttrs (previousPythonAttrs: {
            pname = "test-pytestCheckHook-disabledTestPaths-${previousPythonAttrs.pname}";
            disabledTestPaths = [
              "tests/test_basic.py"
            ]
            ++ previousPythonAttrs.disabledTestPaths or [ ];
          });
          disabledTestPaths-nonexistent = testers.testBuildFailure (
            objprint.overridePythonAttrs (previousPythonAttrs: {
              pname = "test-pytestCheckHook-disabledTestPaths-nonexistent-${previousPythonAttrs.pname}";
              disabledTestPaths = [
                "tests/test_foo.py"
              ]
              ++ previousPythonAttrs.disabledTestPaths or [ ];
            })
          );
          disabledTestPaths-item = objprint.overridePythonAttrs (previousPythonAttrs: {
            pname = "test-pytestCheckHook-disabledTestPaths-item-${previousPythonAttrs.pname}";
            disabledTestPaths = [
              "tests/test_basic.py::TestBasic"
            ]
            ++ previousPythonAttrs.disabledTestPaths or [ ];
          });
          disabledTestPaths-glob = objprint.overridePythonAttrs (previousPythonAttrs: {
            pname = "test-pytestCheckHook-disabledTestPaths-glob-${previousPythonAttrs.pname}";
            disabledTestPaths = [
              "tests/test_obj*.py"
            ]
            ++ previousPythonAttrs.disabledTestPaths or [ ];
          });
          disabledTestPaths-glob-nonexistent = testers.testBuildFailure (
            objprint.overridePythonAttrs (previousPythonAttrs: {
              pname = "test-pytestCheckHook-disabledTestPaths-glob-nonexistent-${previousPythonAttrs.pname}";
              disabledTestPaths = [
                "tests/test_foo*.py"
              ]
              ++ previousPythonAttrs.disabledTestPaths or [ ];
            })
          );
          enabledTests = objprint.overridePythonAttrs (previousPythonAttrs: {
            pname = "test-pytestCheckHook-enabledTests-${previousPythonAttrs.pname}";
            enabledTests = [
              "TestBasic"
            ]
            ++ previousPythonAttrs.disabledTests or [ ];
          });
          enabledTests-expression = objprint.overridePythonAttrs (previousPythonAttrs: {
            __structuredAttrs = true;
            pname = "test-pytestCheckHook-enabledTests-expression-${previousPythonAttrs.pname}";
            enabledTests = [
              "TestBasic and test_print"
              "test_str"
            ]
            ++ previousPythonAttrs.disabledTests or [ ];
          });
          enabledTests-disabledTests = objprint.overridePythonAttrs (previousPythonAttrs: {
            pname = "test-pytestCheckHook-enabledTests-disabledTests-${previousPythonAttrs.pname}";
            enabledTests = [
              "TestBasic"
            ]
            ++ previousPythonAttrs.disabledTests or [ ];
            disabledTests = [
              "test_print"
            ]
            ++ previousPythonAttrs.disabledTests or [ ];
          });
          enabledTestPaths = objprint.overridePythonAttrs (previousPythonAttrs: {
            pname = "test-pytestCheckHook-enabledTestPaths-${previousPythonAttrs.pname}";
            enabledTestPaths = [
              "tests/test_basic.py"
            ]
            ++ previousPythonAttrs.enabledTestPaths or [ ];
          });
          enabledTestPaths-nonexistent = testers.testBuildFailure (
            objprint.overridePythonAttrs (previousPythonAttrs: {
              pname = "test-pytestCheckHook-enabledTestPaths-nonexistent-${previousPythonAttrs.pname}";
              enabledTestPaths = [
                "tests/test_foo.py"
              ]
              ++ previousPythonAttrs.enabledTestPaths or [ ];
            })
          );
          enabledTestPaths-dir = objprint.overridePythonAttrs (previousPythonAttrs: {
            pname = "test-pytestCheckHook-enabledTestPaths-dir-${previousPythonAttrs.pname}";
            enabledTestPaths = [
              "tests"
            ]
            ++ previousPythonAttrs.enabledTestPaths or [ ];
          });
          enabledTestPaths-dir-disabledTestPaths = objprint.overridePythonAttrs (previousPythonAttrs: {
            pname = "test-pytestCheckHook-enabledTestPaths-dir-disabledTestPaths-${previousPythonAttrs.pname}";
            enabledTestPaths = [
              "tests"
            ]
            ++ previousPythonAttrs.enabledTestPaths or [ ];
            disabledTestPaths = [
              "tests/test_basic.py"
            ]
            ++ previousPythonAttrs.disabledTestPaths or [ ];
          });
          enabledTestPaths-glob = objprint.overridePythonAttrs (previousPythonAttrs: {
            pname = "test-pytestCheckHook-enabledTestPaths-glob-${previousPythonAttrs.pname}";
            enabledTestPaths = [
              "tests/test_obj*.py"
            ]
            ++ previousPythonAttrs.enabledTestPaths or [ ];
          });
          enabledTestPaths-glob-nonexistent = testers.testBuildFailure (
            objprint.overridePythonAttrs (previousPythonAttrs: {
              pname = "test-pytestCheckHook-enabledTestPaths-glob-nonexistent-${previousPythonAttrs.pname}";
              enabledTestPaths = [
                "tests/test_foo*.py"
              ]
              ++ previousPythonAttrs.enabledTestPaths or [ ];
            })
          );
          enabledTestPaths-item = objprint.overridePythonAttrs (previousPythonAttrs: {
            pname = "test-pytestCheckHook-enabledTestPaths-item-${previousPythonAttrs.pname}";
            enabledTestPaths = [
              "tests/test_basic.py::TestBasic"
            ]
            ++ previousPythonAttrs.enabledTestPaths or [ ];
          });
        };
      };
    } ./pytest-check-hook.sh
  ) { };

  pythonCatchConflictsHook = callPackage (
    { makePythonHook, setuptools }:
    makePythonHook {
      name = "python-catch-conflicts-hook";
      substitutions =
        let
          useLegacyHook = lib.versionOlder python.pythonVersion "3";
        in
        {
          inherit pythonInterpreter pythonSitePackages;
          catchConflicts =
            if useLegacyHook then
              ../catch_conflicts/catch_conflicts_py2.py
            else
              ../catch_conflicts/catch_conflicts.py;
        }
        // lib.optionalAttrs useLegacyHook {
          inherit setuptools;
        };
      passthru.tests = import ./python-catch-conflicts-hook-tests.nix {
        inherit pythonOnBuildForHost runCommand;
        inherit lib;
        inherit (pkgs) coreutils gnugrep writeShellScript;
      };
    } ./python-catch-conflicts-hook.sh
  ) { };

  pythonImportsCheckHook = callPackage (
    { makePythonHook }:
    makePythonHook {
      name = "python-imports-check-hook.sh";
      substitutions = {
        inherit pythonCheckInterpreter pythonSitePackages;
      };
    } ./python-imports-check-hook.sh
  ) { };

  pythonMetadataCheckHook = callPackage (
    { makePythonHook }:
    makePythonHook {
      name = "python-metadata-check-hook.sh";
      substitutions = {
        inherit pythonInterpreter pythonSitePackages;
        pythonWithPackaging = lib.getExe (pythonOnBuildForHost.withPackages (ps: [ ps.packaging ]));
        retrieveMetadata = ./python-metadata-check-hook-retrieve.py;
        compareMetadata = ./python-metadata-check-hook-compare.py;
      };
      meta = {
        maintainers = [ lib.maintainers.dotlambda ];
      };
    } ./python-metadata-check-hook.sh
  ) { };

  pythonNamespacesHook = callPackage (
    { makePythonHook, buildPackages }:
    makePythonHook {
      name = "python-namespaces-hook.sh";
      substitutions = {
        inherit pythonSitePackages;
        inherit (buildPackages) findutils;
      };
    } ./python-namespaces-hook.sh
  ) { };

  pythonOutputDistHook = callPackage (
    { makePythonHook }:
    makePythonHook {
      name = "python-output-dist-hook";
    } ./python-output-dist-hook.sh
  ) { };

  pythonRecompileBytecodeHook = callPackage (
    { makePythonHook }:
    makePythonHook {
      name = "python-recompile-bytecode-hook";
      substitutions = {
        inherit pythonInterpreter pythonSitePackages;
        compileArgs = lib.concatStringsSep " " (
          [
            "-q"
            "-f"
            "-i -"
          ]
          ++ lib.optionals isPy3k [ "-j $NIX_BUILD_CORES" ]
        );
        bytecodeName = if isPy3k then "__pycache__" else "*.pyc";
      };
    } ./python-recompile-bytecode-hook.sh
  ) { };

  pythonRelaxBuildSystemHook = callPackage (
    { makePythonHook }:
    makePythonHook {
      name = "python-relax-build-system-hook";
      substitutions = {
        pythonInterpreter =
          (pythonOnBuildForHost.withPackages (ps: [
            ps.packaging
            ps.tomlkit
          ])).interpreter;
        script = ./python-relax-build-system-hook.py;
      };
    } ./python-relax-build-system-hook.sh
  ) { };

  pythonRelaxDepsHook = callPackage (
    { makePythonHook, wheel }:
    makePythonHook {
      name = "python-relax-deps-hook";
      substitutions = {
        inherit pythonInterpreter pythonSitePackages wheel;
      };
    } ./python-relax-deps-hook.sh
  ) { };

  pythonRemoveBinBytecodeHook = callPackage (
    { makePythonHook }:
    makePythonHook {
      name = "python-remove-bin-bytecode-hook";
    } ./python-remove-bin-bytecode-hook.sh
  ) { };

  pythonRemoveTestsDirHook = callPackage (
    { makePythonHook }:
    makePythonHook {
      name = "python-remove-tests-dir-hook";
      substitutions = {
        inherit pythonSitePackages;
      };
    } ./python-remove-tests-dir-hook.sh
  ) { };

  pythonRuntimeDepsCheckHook = callPackage (
    { makePythonHook, packaging }:
    makePythonHook {
      name = "python-runtime-deps-check-hook.sh";
      propagatedBuildInputs = [ packaging ];
      substitutions = {
        inherit pythonInterpreter pythonSitePackages;
        hook = ./python-runtime-deps-check-hook.py;
      };
    } ./python-runtime-deps-check-hook.sh
  ) { };

  setuptoolsBuildHook = callPackage (
    {
      makePythonHook,
      setuptools,
      wheel,
    }:
    makePythonHook {
      name = "setuptools-build-hook";
      propagatedBuildInputs = [
        setuptools
        wheel
      ];
      substitutions = {
        inherit pythonInterpreter setuppy;
        # python2.pkgs.setuptools does not support parallelism
        setuptools_has_parallel = setuptools != null && lib.versionAtLeast setuptools.version "69";
      };
    } ./setuptools-build-hook.sh
  ) { };

  stestrCheckHook = callPackage (
    { makePythonHook }:
    makePythonHook {
      name = "stestr-check-hook";
      propagatedBuildInputs = [ stestr ];
      substitutions = {
        inherit pythonCheckInterpreter;
      };
    } ./stestr-check-hook.sh
  ) { };

  unittestCheckHook = callPackage (
    {
      stdenvNoCC,
      testers,
      makePythonHook,
      khanaa,
      unittestCheckHook,
    }:
    makePythonHook {
      name = "unittest-check-hook";
      substitutions = {
        inherit pythonCheckInterpreter;
        unittestCheckHookRunner = ./unittest-check-hook-runner.py;
      };
      passthru = {
        tests =
          let
            test-khanaa = khanaa.overrideAttrs (
              finalAttrs: previousAttrs: {
                pname = "test-unittestCheckHook-khanaa";
                doInstallCheck = true;
                dontCheckPythonMetadata = true;
              }
            );
            # test_selection.TestSelection.test_bad and test_2_bad always fail,
            # so a build succeeds only when the test selection excludes them.
            test-sample = stdenvNoCC.mkDerivation {
              name = "test-unittestCheckHook-sample";
              src = ./unittest-check-hook-test/sample;
              nativeBuildInputs = [ unittestCheckHook ];
              unittestStartDir = "test";
              dontConfigure = true;
              dontBuild = true;
              installPhase = ''
                runHook preInstall
                touch "$out"
                runHook postInstall
              '';
            };
          in
          rec {
            inherit test-khanaa;
            test-khanaa-dontUseUnittestDiscover-enabledTestPaths = test-khanaa.overrideAttrs {
              pname = "test-unittestCheckHook-khanaa-dontUseUnittestDiscover-enabledTestPaths";
              dontUseUnittestDiscover = true;
              enabledTestPaths = [
                "tests/test_*n.py"
                "tests.test_homophone"
              ];
            };
            test-khanaa-dontUseUnittestDiscover-enabledTestPaths-null = testers.testBuildFailure' {
              drv = test-khanaa-dontUseUnittestDiscover-enabledTestPaths.overrideAttrs {
                pname = "test-unittestCheckHook-khanaa-dontUseUnittestDiscover-enabledTestPaths-null";
                enabledTestPaths = null;
              };
              expectedBuilderLogEntries = [
                "non-empty enabledTestPaths"
              ];
            };
            test-khanaa-dontUseUnittestDiscover-enabledTestPaths-unmatched-glob = testers.testBuildFailure' {
              drv = test-khanaa-dontUseUnittestDiscover-enabledTestPaths.overrideAttrs {
                pname = "test-unittestCheckHook-khanaa-dontUseUnittestDiscover-enabledTestPaths-unmatched-glob";
                enabledTestPaths = [
                  "tests/test_*.py"
                  # This matches no paths.
                  "tests/*_test.py"
                ];
              };
              expectedBuilderLogEntries = [
                "matches no paths"
              ];
            };
            test-khanaa-unittestStartDir = test-khanaa.overrideAttrs {
              pname = "test-unittestCheckHook-khanaa-unittestStartDir";
              unittestStartDir = "tests";
            };
            test-khanaa-unittestFilePattern = test-khanaa.overrideAttrs {
              pname = "test-unittestCheckHook-khanaa-unittestFilePattern";
              unittestFilePattern = "test_*n.py";
            };
            test-khanaa-enabledTests = test-khanaa.overrideAttrs {
              pname = "test-unittestCheckHook-enabledTests";
              enabledTests = [
                "test_general"
                "test_setting_form"
              ];
            };
            test-sample-unselected = testers.testBuildFailure' {
              drv = test-sample;
              expectedBuilderLogEntries = [
                "FAILED (failures=2)"
              ];
            };
            test-sample-enabledTests = test-sample.overrideAttrs {
              name = "test-unittestCheckHook-sample-enabledTests";
              enabledTests = [ "good" ];
            };
            test-sample-disabledTests = test-sample.overrideAttrs {
              name = "test-unittestCheckHook-sample-disabledTests";
              disabledTests = [
                # Sub-string of the test method name
                "test_bad"
                # Glob, which has to match the full name
                "*.TestSelection.test_*_bad"
              ];
            };
            # disabledTests deselects among the tests selected by enabledTests.
            test-sample-enabledTests-disabledTests = test-sample.overrideAttrs {
              name = "test-unittestCheckHook-sample-enabledTests-disabledTests";
              enabledTests = [
                "good"
                "test_bad"
              ];
              disabledTests = [ "test_bad" ];
            };
            test-sample-enabledTests-disabledTests-remaining = testers.testBuildFailure' {
              drv = test-sample.overrideAttrs {
                name = "test-unittestCheckHook-sample-enabledTests-disabledTests-remaining";
                enabledTests = [ "bad" ];
                disabledTests = [ "test_2_bad" ];
              };
              expectedBuilderLogEntries = [
                "unittestCheckHook: deselected test_selection.TestSelection.test_2_bad"
                "Ran 1 test"
                "FAILED (failures=1)"
              ];
            };
            test-sample-disabledTests-structuredAttrs = test-sample-disabledTests.overrideAttrs {
              name = "test-unittestCheckHook-sample-disabledTests-structuredAttrs";
              __structuredAttrs = true;
            };
            test-sample-dontUseUnittestDiscover-disabledTests = test-sample-disabledTests.overrideAttrs {
              name = "test-unittestCheckHook-sample-dontUseUnittestDiscover-disabledTests";
              dontUseUnittestDiscover = true;
              # The runner should import from the current directory as `python -m unittest` does.
              preCheck = ''
                cd test
              '';
              enabledTestPaths = [ "test_selection.py" ];
            };
          };
      };
    } ./unittest-check-hook.sh
  ) { };

  venvShellHook = disabledIf (!isPy3k) (
    callPackage (
      { makePythonHook, ensureNewerSourcesForZipFilesHook }:
      makePythonHook {
        name = "venv-shell-hook";
        propagatedBuildInputs = [ ensureNewerSourcesForZipFilesHook ];
        substitutions = {
          inherit pythonInterpreter;
        };
      } ./venv-shell-hook.sh
    ) { }
  );

  wheelUnpackHook = callPackage (
    { makePythonHook, wheel }:
    makePythonHook {
      name = "wheel-unpack-hook.sh";
      propagatedBuildInputs = [ wheel ];
    } ./wheel-unpack-hook.sh
  ) { };

  wrapPython = callPackage ../wrap-python.nix {
    inherit (pkgs.buildPackages) makeWrapper;
  };

  sphinxHook = callPackage (
    { makePythonHook, installShellFiles }:
    makePythonHook {
      name = "python${python.pythonVersion}-sphinx-hook";
      propagatedBuildInputs = [
        pythonOnBuildForHost.pkgs.sphinx
        installShellFiles
      ];
      substitutions = {
        sphinxBuild = "${pythonOnBuildForHost.pkgs.sphinx}/bin/sphinx-build";
      };
    } ./sphinx-hook.sh
  ) { };
}

{
  lib,
  buildPythonPackage,
  fetchPypi,
  gevent,
  pytestCheckHook,
  setuptools,
  watchdog,
}:

buildPythonPackage rec {
  pname = "watchdog-gevent";
  version = "0.2.1";
  pyproject = true;

  src = fetchPypi {
    pname = "watchdog_gevent";
    inherit version;
    hash = "sha256-rmuU0PjIzhxZVs2GX2ErYfRWzxmAF0S7olo0n+jowzc=";
  };

  postPatch = ''
    sed -i setup.cfg \
      -e 's:--cov watchdog_gevent::' \
      -e 's:--cov-report html::'

    substituteInPlace tests/test_observer.py \
<<<<<<< HEAD
<<<<<<< HEAD
=======
<<<<<<< HEAD
=======
      --replace-fail 'subprocess.run(["touch", __file__])' 'subprocess.run(["cp", "setup.py", __file__])' \
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
      --replace-fail 'subprocess.run(["touch", __file__])' 'subprocess.run(["cp", "setup.py", __file__])' \
=======
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
      --replace-fail 'events == [FileModifiedEvent(__file__)]' 'FileModifiedEvent(__file__) in events'
  '';

  build-system = [ setuptools ];

  dependencies = [
    gevent
    watchdog
  ];

  nativeCheckInputs = [ pytestCheckHook ];

  pythonImportsCheck = [ "watchdog_gevent" ];

  meta = {
    description = "Gevent-based observer for watchdog";
    homepage = "https://github.com/Bogdanp/watchdog_gevent";
    license = lib.licenses.asl20;
    maintainers = with lib.maintainers; [ traxys ];
  };
}

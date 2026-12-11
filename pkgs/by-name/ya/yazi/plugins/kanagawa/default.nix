{
  lib,
  fetchFromGitHub,
  mkYaziPlugin,
}:
mkYaziPlugin {
  pname = "kanagawa.yazi";
<<<<<<< HEAD
<<<<<<< HEAD
  version = "0-unstable-2026-01-02";
=======
<<<<<<< HEAD
  version = "0-unstable-2026-01-02";
=======
  version = "0-unstable-2026-12-06";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
  version = "0-unstable-2026-12-06";
=======
  version = "0-unstable-2026-01-02";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)

  src = fetchFromGitHub {
    owner = "dangooddd";
    repo = "kanagawa.yazi";
<<<<<<< HEAD
<<<<<<< HEAD
    rev = "04985d12842b06bdb3ad5f1b3d7abc631059b7f5";
    hash = "sha256-Yz0zRVzmgbrk0m7OkItxIK6W0WkPze/t09pWFgziNrw=";
=======
<<<<<<< HEAD
    rev = "04985d12842b06bdb3ad5f1b3d7abc631059b7f5";
    hash = "sha256-Yz0zRVzmgbrk0m7OkItxIK6W0WkPze/t09pWFgziNrw=";
=======
    rev = "cd5d4374f04e77a49587784b2c779a641ed585f9";
    hash = "sha256-nUVAKX2YoBa+gCuMG6uNGA+Pfwq0PJHoQcj9P/xz24I=";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
    rev = "cd5d4374f04e77a49587784b2c779a641ed585f9";
    hash = "sha256-nUVAKX2YoBa+gCuMG6uNGA+Pfwq0PJHoQcj9P/xz24I=";
=======
    rev = "04985d12842b06bdb3ad5f1b3d7abc631059b7f5";
    hash = "sha256-Yz0zRVzmgbrk0m7OkItxIK6W0WkPze/t09pWFgziNrw=";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
  };

  meta = {
    description = "Kanagawa theme for Yazi";
    homepage = "https://github.com/dangooddd/kanagawa.yazi";
    license = lib.licenses.mit;
    maintainers = [ lib.maintainers.es-sai-fi ];
  };
}

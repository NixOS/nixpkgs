{
  callPackage,
  fetchurl,
  ...
}@args:

callPackage ./generic.nix (
  args
  // {
<<<<<<< HEAD
<<<<<<< HEAD
=======
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
<<<<<<< HEAD
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
    version = "1.93.0-beta1";
    src = fetchurl {
      url = "https://archives.boost.io/beta/1.93.0.beta1/source/boost_1_93_0_b1.tar.bz2";
      hash = "sha256-0ZURX0iM8aMGcKAFln8oqTNHHwAVHk7vN7Y+CF9gUo0=";
<<<<<<< HEAD
=======
=======
=======
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
    version = "1.93.0";
    src = fetchurl {
      url = "https://archives.boost.io/release/1.93.0/source/boost_1_93_0.tar.bz2";
      hash = "sha256-85ipJxw2PHprtR9Xc025Im3YqJviutZ5K6kGyeWw/rs=";
<<<<<<< HEAD
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
=======
    version = "1.93.0-beta1";
    src = fetchurl {
      url = "https://archives.boost.io/beta/1.93.0.beta1/source/boost_1_93_0_b1.tar.bz2";
      hash = "sha256-0ZURX0iM8aMGcKAFln8oqTNHHwAVHk7vN7Y+CF9gUo0=";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
    };
  }
)

{
  callPackage,
  fetchurl,
  ...
}@args:

callPackage ./generic.nix (
  args
  // {
    version = "1.93.0-beta1";
    src = fetchurl {
      url = "https://archives.boost.io/beta/1.93.0.beta1/source/boost_1_93_0_b1.tar.bz2";
      hash = "sha256-0ZURX0iM8aMGcKAFln8oqTNHHwAVHk7vN7Y+CF9gUo0=";
    };
  }
)

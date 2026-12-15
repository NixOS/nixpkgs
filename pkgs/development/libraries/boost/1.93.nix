{
  callPackage,
  fetchurl,
  ...
}@args:

callPackage ./generic.nix (
  args
  // {
    version = "1.93.0";
    src = fetchurl {
      url = "https://archives.boost.io/release/1.93.0/source/boost_1_93_0.tar.bz2";
      hash = "sha256-85ipJxw2PHprtR9Xc025Im3YqJviutZ5K6kGyeWw/rs=";
    };
  }
)

{
  callPackage,
  jdk25,
}:

callPackage ./common.nix {
  version = "16.3.1";
  jdk = jdk25;
  icon = "i4j_extf_12_11o2e4f_wkw4tw.png";
  hashes = {
    linux = "sha256-eALNgufp2xhU+3KnzkfTYgQxx2pPrBQCoCAYbnrkl7c=";
    darwin = "sha256-LetpdiajIoLyEDliLgwjfc+Hs6Q2QQOXcUwHmNt3ErA=";
  };
}

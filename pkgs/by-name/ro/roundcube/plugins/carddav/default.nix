{ roundcubePlugin, fetchzip }:

roundcubePlugin rec {
  pname = "carddav";
  version = "5.1.5";

  src = fetchzip {
    url = "https://github.com/mstilkerich/rcmcarddav/releases/download/v${version}/carddav-v${version}.tar.gz";
    sha256 = "sha256-v+3qVVr+FvrX0OnDyD1uOtDhhFKw+Lh1ALx4yoi6iig=";
  };
}

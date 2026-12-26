{ mkTdarr, ccextractor }:

mkTdarr {
  pname = "tdarr-server";
  component = "server";

  hashes = {
    linux_x64 = "sha256-PP8rA7VKC4Ans03AdCnvJqJIn8qIrxn0YZvueWzMlbk=";
    linux_arm64 = "sha256-lRG5apKwXFaZ+kedfy+jARsMefGxNFk3cAYRYbUSL04=";
    darwin_arm64 = "sha256-vyj3t/T7iYihbo3eUe/P05f4KkeGMwhVvjGnEIae3CI=";
  };

  includeInPath = [ ccextractor ];
  installIcons = true;
}

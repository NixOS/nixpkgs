{
  deno,
  fetchFromCodeberg,
  fetchFromGitHub,
  fetchurl,
  stdenvNoCC,
}:

# TODO: update with cartes

let
  osmandResources = fetchFromGitHub {
    owner = "osmandapp";
    repo = "OsmAnd-resources";
    rev = "8c50e17d79910c60dfcd7a037526a7c0a948ad0f";
    hash = "sha256-/f5VqqLaiGqGRwDQzztyv5CTZxeiy1QUoLaU/7ofZZw=";
  };

  # The script imports this module from deno.land.
  denoBash = fetchurl {
    name = "bash.ts";
    url = "https://raw.githubusercontent.com/justinawrey/bash/refs/tags/0.2.0/mod.ts";
    hash = "sha256-rPyhsPAkmH8V/xz0etN6SkoMU/QHW2L9lOuRkV30aCM=";
  };
in

stdenvNoCC.mkDerivation {
  name = "cartes-osmand-icons";
  __structuredAttrs = true;
  strictDeps = true;

  src = fetchFromCodeberg {
    owner = "cartes";
    repo = "serveur";
    rev = "d1c413b6f09ebd96159e244831fa759440084667";
    hash = "sha256-6UD7oel8w7Itd0n18eG9zEw7ZSUh432G230DeSfQ7rU=";
  };

  patches = [
    ./use-prefetched-osmand.patch
  ];

  postPatch = ''
    substituteInPlace osm/fetchOsmandIcons.ts \
      --replace-fail 'https://deno.land/x/bash/mod.ts' '${denoBash}'
  '';

  nativeBuildInputs = [ deno ];

  env.NIX_OSMAND_RESOURCES = osmandResources;

  dontConfigure = true;
  dontBuild = true;

  installPhase = ''
    runHook preInstall

    export DENO_DIR=$(mktemp -d)
    deno run --allow-env --allow-read --allow-write --allow-run \
      osm/fetchOsmandIcons.ts

    mkdir -p $out
    cp osm/osmandIcons.json $out/osmAndIcons.json
    cp -r osmand-icons $out/osmand-icons

    runHook postInstall
  '';
}

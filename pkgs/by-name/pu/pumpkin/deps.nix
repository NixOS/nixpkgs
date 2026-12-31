{ fetchurl }:
{
  minecraft-server-jar = fetchurl {
    url = "https://piston-data.mojang.com/v1/objects/61082a6d523bb729ae1e775a0c3c74bdee576c27/server.jar";
    hash = "sha256-G3EIAi1ziqVYrkg0zDYfn8AIL2O51JYvIbGRhm5iRl0=";
  };
}

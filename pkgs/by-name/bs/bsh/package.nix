{
  lib,
  fetchurl,
}:

fetchurl (finalAttrs: {
  name = "${finalAttrs.pname}-${finalAttrs.version}.jar";
  pname = "bsh";
  version = "3.0.0";
  url = "https://github.com/beanshell/beanshell/releases/download/${finalAttrs.version}/bsh-${finalAttrs.version}.jar";
  hash = "sha256-9vlJW/yM6SF9fnxDy2ae3E0W6YN8mh4NmZfWqodg8gI=";
  meta = {
    license = lib.licenses.asl20;
  };
})

{
  buildPecl,
  lib,
  zstd,
  pkg-config,
  fetchFromGitHub,
}:

buildPecl (finalAttrs: {
  pname = "zstd";
  version = "0.19.1";

  src = fetchFromGitHub {
    owner = "kjdev";
    repo = "php-ext-zstd";
    tag = finalAttrs.version;
    hash = "sha256-Sez7Kj8MTLkv3dCMmnzcsrMAxNIOdBtVw/hX1plVafU=";
  };

  nativeBuildInputs = [ pkg-config ];

  buildInputs = [ zstd ];

  configureFlags = [ "--with-libzstd" ];

  meta = {
    description = "Zstd Extension for PHP";
    license = lib.licenses.mit;
    homepage = "https://github.com/kjdev/php-ext-zstd";
    maintainers = [ ];
  };
})

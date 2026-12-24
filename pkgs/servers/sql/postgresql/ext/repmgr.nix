{
  curl,
  fetchFromGitHub,
  flex,
  json_c,
  lib,
  postgresql,
  postgresqlBuildExtension,
}:

postgresqlBuildExtension (finalAttrs: {
  pname = "repmgr";
  version = "5.5.2";

  src = fetchFromGitHub {
    owner = "EnterpriseDB";
    repo = "repmgr";
    tag = "v${finalAttrs.version}";
    hash = "sha256-8nByZXVFNQWMregW3fb98dfrroDNTzcu8lm4R0Mlw0I=";
  };

  nativeBuildInputs = [ flex ];

  buildInputs = postgresql.buildInputs ++ [
    curl
    json_c
  ];

  # Remove when https://github.com/EnterpriseDB/repmgr/issues/916 is solved.
  env.NIX_CFLAGS_COMPILE = "-std=gnu11";

  meta = {
    homepage = "https://repmgr.org/";
    description = "Replication manager for PostgreSQL cluster";
    license = lib.licenses.postgresql;
    platforms = postgresql.meta.platforms;
    maintainers = with lib.maintainers; [ zimbatm ];
  };
})

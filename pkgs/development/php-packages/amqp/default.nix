{
  buildPecl,
  lib,
<<<<<<< HEAD
<<<<<<< HEAD
  php,
=======
<<<<<<< HEAD
  php,
=======
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
=======
  php,
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
  rabbitmq-c,
  fetchFromGitHub,
}:

buildPecl (finalAttrs: {
  pname = "amqp";
<<<<<<< HEAD
<<<<<<< HEAD
  version = "2.2.0";
=======
<<<<<<< HEAD
  version = "2.2.0";
=======
  version = "2.3.0";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
  version = "2.3.0";
=======
  version = "2.2.0";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)

  src = fetchFromGitHub {
    owner = "php-amqp";
    repo = "php-amqp";
    tag = "v${finalAttrs.version}";
<<<<<<< HEAD
<<<<<<< HEAD
    hash = "sha256-HgwuQWxJFno24yo26qM30Qb8s3L9mYVntvMxC2MYxTk=";
=======
<<<<<<< HEAD
    hash = "sha256-HgwuQWxJFno24yo26qM30Qb8s3L9mYVntvMxC2MYxTk=";
=======
    hash = "sha256-domsiwS5teMayeNqYfLNaAH84RtesQZzvgG90aRt4jE=";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
    hash = "sha256-domsiwS5teMayeNqYfLNaAH84RtesQZzvgG90aRt4jE=";
=======
    hash = "sha256-HgwuQWxJFno24yo26qM30Qb8s3L9mYVntvMxC2MYxTk=";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
  };

  buildInputs = [ rabbitmq-c ];

  env.AMQP_DIR = rabbitmq-c;

  meta = {
<<<<<<< HEAD
<<<<<<< HEAD
    broken = lib.versionAtLeast php.version "8.6";
=======
<<<<<<< HEAD
    broken = lib.versionAtLeast php.version "8.6";
=======
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
=======
    broken = lib.versionAtLeast php.version "8.6";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
    changelog = "https://github.com/php-amqp/php-amqp/releases/tag/v${finalAttrs.version}";
    description = "PHP extension to communicate with any AMQP compliant server";
    license = lib.licenses.php301;
    homepage = "https://github.com/php-amqp/php-amqp";
    teams = [ lib.teams.php ];
  };
})

{
  lib,
  buildPythonPackage,
  fetchFromGitHub,
  setuptools,
  aws-c-auth,
  aws-c-cal,
  aws-c-common,
  aws-c-compression,
  aws-c-event-stream,
  aws-c-http,
  aws-c-io,
  aws-c-mqtt,
  aws-c-s3,
  aws-checksums,
  aws-lc,
  s2n-tls,
}:

buildPythonPackage (finalAttrs: {
  pname = "awscrt";
  version = "0.38.3";
  pyproject = true;

  src = fetchFromGitHub {
    owner = "awslabs";
    repo = "aws-crt-python";
    tag = "v${finalAttrs.version}";
    hash = "sha256-FdVbYVs+fMLFo8y/MKnxoMaizCHUm8Tn1wku84NvGFE=";
  };

  postPatch = ''
    substituteInPlace awscrt/__init__.py \
      --replace-fail "__version__ = '1.0.0.dev0'" "__version__ = '${finalAttrs.version}'"

    substituteInPlace setup.py \
      --replace-fail "libname='crypto'" "libname='crypto-awslc'"
  '';

  build-system = [ setuptools ];

  buildInputs = [
    aws-c-auth
    aws-c-cal
    aws-c-common
    aws-c-compression
    aws-c-event-stream
    aws-c-http
    aws-c-io
    aws-c-mqtt
    aws-c-s3
    aws-checksums
    aws-lc
    s2n-tls
  ];

  pythonImportsCheck = [ "awscrt" ];

  # Unable to import test module
  # https://github.com/awslabs/aws-crt-python/issues/281
  doCheck = false;

  env.AWS_CRT_BUILD_USE_SYSTEM_LIBS = 1;

  meta = {
    homepage = "https://github.com/awslabs/aws-crt-python";
    changelog = "https://github.com/awslabs/aws-crt-python/releases/tag/v${finalAttrs.version}";
    description = "Python bindings for the AWS Common Runtime";
    license = lib.licenses.asl20;
    maintainers = with lib.maintainers; [ davegallant ];
  };
})

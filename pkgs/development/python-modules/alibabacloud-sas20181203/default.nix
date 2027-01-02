{
  lib,
  alibabacloud-gateway-pop,
  alibabacloud-tea-openapi,
  buildPythonPackage,
  darabonba-core,
  fetchPypi,
  setuptools,
}:

buildPythonPackage (finalAttrs: {
  pname = "alibabacloud-sas20181203";
  version = "12.4.1";
  pyproject = true;

  src = fetchPypi {
    pname = "alibabacloud_sas20181203";
    inherit (finalAttrs) version;
    hash = "sha256-l2G/N2W+i3+8lxw89zRQ2T/nETYLHHXO/oi8IGQS63E=";
  };

  build-system = [ setuptools ];

  dependencies = [
    alibabacloud-gateway-pop
    alibabacloud-tea-openapi
    darabonba-core
  ];

  pythonImportsCheck = [ "alibabacloud_sas20181203" ];

  # Module has no tests
  doCheck = false;

  meta = {
    description = "Alibaba Cloud Threat Detection (20181203) SDK Library for Python";
    homepage = "https://pypi.org/project/alibabacloud-sas20181203/";
    license = lib.licenses.asl20;
    maintainers = with lib.maintainers; [ fab ];
  };
})

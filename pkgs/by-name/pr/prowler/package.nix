{
  lib,
  fetchFromGitHub,
  kingfisher,
  nix-update-script,
  python3Packages,
}:

python3Packages.buildPythonApplication (finalAttrs: {
  pname = "prowler";
<<<<<<< HEAD
<<<<<<< HEAD
  version = "5.54.0";
=======
<<<<<<< HEAD
  version = "5.54.0";
=======
  version = "5.55.0";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
  version = "5.55.0";
=======
  version = "5.54.0";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
  pyproject = true;

  src = fetchFromGitHub {
    owner = "prowler-cloud";
    repo = "prowler";
    tag = finalAttrs.version;
<<<<<<< HEAD
<<<<<<< HEAD
    hash = "sha256-GnsSHuEDmrKk8tkW5YVo1et6MrziOQGaCRA/SA/sc7E=";
=======
<<<<<<< HEAD
    hash = "sha256-GnsSHuEDmrKk8tkW5YVo1et6MrziOQGaCRA/SA/sc7E=";
=======
    hash = "sha256-+SAmLHKMvid0tkR7ktYusTrsx48pjOsYTGbOHwxXv3M=";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
    hash = "sha256-+SAmLHKMvid0tkR7ktYusTrsx48pjOsYTGbOHwxXv3M=";
=======
    hash = "sha256-GnsSHuEDmrKk8tkW5YVo1et6MrziOQGaCRA/SA/sc7E=";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
  };

  postPatch = ''
    substituteInPlace pyproject.toml \
      --replace-fail "hatchling==1.32.0" "hatchling"
    substituteInPlace prowler/providers/azure/azure_provider.py \
      --replace-fail \
        "from azure.mgmt.resource import ResourceManagementClient" \
        "from azure.mgmt.resource.resources import ResourceManagementClient"
  '';

  pythonRelaxDeps = true;

  pythonRemoveDeps = [ "kingfisher-bin" ];

  build-system = with python3Packages; [ hatchling ];

  dependencies = with python3Packages; [
    alibabacloud-actiontrail20200706
    alibabacloud-credentials
    alibabacloud-cs20151215
    alibabacloud-ecs20140526
    alibabacloud-oss20190517
    alibabacloud-ram20150501
    alibabacloud-sas20181203
    alibabacloud-sts20150401
    alibabacloud-tea-openapi
    alibabacloud-vpc20160428
    alibabacloud-gateway-oss-util
    alibabacloud-rds20140815
    alibabacloud-sls20201230
    alive-progress
    azure-identity
    azure-keyvault-keys
    azure-mgmt-apimanagement
    azure-mgmt-applicationinsights
    azure-mgmt-authorization
    azure-mgmt-cognitiveservices
    azure-mgmt-compute
    azure-mgmt-containerregistry
    azure-mgmt-containerservice
    azure-mgmt-cosmosdb
    azure-mgmt-databricks
    azure-mgmt-keyvault
    azure-mgmt-loganalytics
    azure-mgmt-monitor
    azure-mgmt-network
    azure-mgmt-postgresqlflexibleservers
    azure-mgmt-rdbms
    azure-mgmt-recoveryservices
    azure-mgmt-recoveryservicesbackup
    azure-mgmt-resource
    azure-mgmt-search
    azure-mgmt-security
    azure-mgmt-sql
    azure-mgmt-storage
    azure-mgmt-subscription
    azure-mgmt-web
    azure-monitor-query
    azure-storage-blob
    boto3
    botocore
    cloudflare
    colorama
    cryptography
    dash
    dash-bootstrap-components
    defusedxml
    detect-secrets
    dulwich
    google-api-python-client
    google-auth-httplib2
    h2
    huaweicloudsdkcore
    huaweicloudsdkcts
    huaweicloudsdkecs
    huaweicloudsdkelb
    huaweicloudsdkevs
    huaweicloudsdkiam
    huaweicloudsdkkms
    huaweicloudsdkobs
    huaweicloudsdkrds
    huaweicloudsdksmn
    huaweicloudsdkvpc
    huaweicloudsdkwaf
    jsonschema
    kubernetes
    linode-api4
    markdown
    microsoft-kiota-abstractions
    msgraph-sdk
    numpy
    oci
    okta
    openstacksdk
    pandas
    py-iam-expand
    py-ocsf-models
    pydantic
    pygithub
    python-dateutil
    pytz
    regex
    scaleway
    schema
    shodan
    slack-sdk
    stackit-core
    stackit-iaas
    stackit-objectstorage
    stackit-resourcemanager
    stackit-ske
    tabulate
    truststore
    tzlocal
    uuid6
    zstandard
  ];

  postFixup = ''
    wrapProgram $out/bin/prowler --prefix PATH : "${lib.makeBinPath [ kingfisher ]}"
  '';

  pythonImportsCheck = [ "prowler" ];

  passthru.updateScript = nix-update-script { };

  meta = {
    description = "Security tool to perform Cloud Security best practices assessments";
    homepage = "https://github.com/prowler-cloud/prowler";
    changelog = "https://github.com/prowler-cloud/prowler/releases/tag/${finalAttrs.src.tag}";
    license = lib.licenses.asl20;
    maintainers = with lib.maintainers; [ fab ];
    mainProgram = "prowler";
  };
})

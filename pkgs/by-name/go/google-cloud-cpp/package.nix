{
  lib,
  stdenv,
  fetchFromGitHub,
  fetchpatch,
  replaceVars,
  c-ares,
  cmake,
  crc32c,
  curl,
  gbenchmark,
  grpc,
  gtest,
  ninja,
  nlohmann_json,
  openssl,
  pkg-config,
  protobuf,
  pkgsBuildHost,
  testers,
  # default list of APIs: https://github.com/googleapis/google-cloud-cpp/blob/v2.44.0/cmake/GoogleCloudCppFeatures.cmake#L24
  apis ? [ "*" ],
  staticOnly ? stdenv.hostPlatform.isStatic,
}:
let
  # defined in cmake/GoogleapisConfig.cmake
  googleapisRev = "8cd3749f4b98f2eeeef511c16431979aeb3a6502";
  googleapis = fetchFromGitHub {
    name = "googleapis-src";
    owner = "googleapis";
    repo = "googleapis";
    rev = googleapisRev;
    hash = "sha256-w7jq21qLEiMhuI20C6iUeSskAfZCkZgDCPu5Flr8D48=";
  };
in
stdenv.mkDerivation (finalAttrs: {
  pname = "google-cloud-cpp";
  version = "2.44.0";

  src = fetchFromGitHub {
    owner = "googleapis";
    repo = "google-cloud-cpp";
    tag = "v${finalAttrs.version}";
    hash = "sha256-vE3oGGT33cITdAd4e5Xnlx9tX5Sz+wIFQXzj5hdcGDI=";
  };

  patches = [
    (replaceVars ./hardcode-googleapis-path.patch {
      url = googleapis;
    })

    # this is included in an upstream release, but we're WAY behind on
    # google-cloud-cpp versions
    (fetchpatch {
      name = "openssl4-compat.patch";
      url = "https://github.com/googleapis/google-cloud-cpp/commit/b67a379263b6fc36fcfcbe779df02b6eec573f2a.patch";
      hash = "sha256-YVd19JS/25Hx5ZVF6UC08U0h9DhzyHf8Bvm53PTXzQk=";
    })
  ];

  # After 30acc3c, the configPhase fails with:
  # Target "spanner_database_admin_client_samples" links to:
  #   google-cloud-cpp::universe_domain
  # but the target was not found.
  #
  # So, we explicitly add `universe_domain` to the list of default features
  #
  # Also, we add the missing `<algorithm>` header to fix
  # "error: 'transform' is not a member of 'std'"
  postPatch = ''
    substituteInPlace cmake/GoogleCloudCppFeatures.cmake \
      --replace-fail \
        "bigtable;bigquery;iam;logging;pubsub;spanner;storage" \
        "bigtable;bigquery;iam;logging;pubsub;spanner;storage;universe_domain" \

    sed -e '1i #include <algorithm>' -i google/cloud/testing_util/command_line_parsing.cc
  '';

  nativeBuildInputs = [
    cmake
    ninja
    pkg-config
  ];

  buildInputs = [
    c-ares
    openssl
    gbenchmark
  ];

  propagatedBuildInputs = [
    crc32c
    (curl.override { inherit openssl; })
    grpc
    gtest
    nlohmann_json
    protobuf
  ];

  strictDeps = true;

  doInstallCheck = true;

  preInstallCheck =
    let
      # These paths are added to (DY)LD_LIBRARY_PATH because they contain
      # testing-only shared libraries that do not need to be installed, but
      # need to be loadable by the test executables.
      #
      # Setting (DY)LD_LIBRARY_PATH is only necessary when building shared libraries.
      additionalLibraryPaths = [
        "$PWD/google/cloud/bigtable"
        "$PWD/google/cloud/bigtable/benchmarks"
        "$PWD/google/cloud/pubsub"
        "$PWD/google/cloud/spanner"
        "$PWD/google/cloud/spanner/benchmarks"
        "$PWD/google/cloud/storage"
        "$PWD/google/cloud/storage/benchmarks"
        "$PWD/google/cloud/testing_util"
      ];
      ldLibraryPathName = "${lib.optionalString stdenv.hostPlatform.isDarwin "DY"}LD_LIBRARY_PATH";
    in
    lib.optionalString finalAttrs.doInstallCheck (
      lib.optionalString (!staticOnly) ''
        export ${ldLibraryPathName}=${lib.concatStringsSep ":" additionalLibraryPaths}
      ''
    );

  installCheckPhase =
    let
      disabledTests = ''
        bigtable_internal_data_connection_impl_test
      ''
      + lib.optionalString stdenv.hostPlatform.isDarwin ''
        common_internal_async_connection_ready_test
        bigtable_async_read_stream_test
        bigtable_metadata_update_policy_test
        bigtable_bigtable_benchmark_test
        bigtable_embedded_server_test
      '';
    in
    ''
      runHook preInstallCheck

      # Disable any integration tests, which need to contact the internet.
      ctest \
        --label-exclude integration-test \
        --exclude-from-file <(echo '${disabledTests}')

      runHook postInstallCheck
    '';

  nativeInstallCheckInputs = lib.optionals finalAttrs.doInstallCheck [
    gbenchmark
    gtest
  ];

  cmakeFlags = [
    (lib.cmakeBool "BUILD_SHARED_LIBS" (!staticOnly))
    # unconditionally build tests to catch linker errors as early as possible
    # this adds a good chunk of time to the build
    (lib.cmakeBool "BUILD_TESTING" true)
    (lib.cmakeBool "GOOGLE_CLOUD_CPP_ENABLE_EXAMPLES" false)

    # Explicitly set this variable to true as otherwise `universe_domain` will be filtered out
    # See https://github.com/googleapis/google-cloud-cpp/pull/15820 for context
    (lib.cmakeBool "GOOGLE_CLOUD_CPP_ENABLE_UNIVERSE_DOMAIN" true)
  ]
  ++ lib.optionals (apis != [ "*" ]) [
    (lib.cmakeFeature "GOOGLE_CLOUD_CPP_ENABLE" (lib.concatStringsSep ";" apis))
  ]
  ++ lib.optionals (stdenv.buildPlatform != stdenv.hostPlatform) [
    (lib.cmakeFeature "GOOGLE_CLOUD_CPP_GRPC_PLUGIN_EXECUTABLE" "${lib.getBin pkgsBuildHost.grpc}/bin/grpc_cpp_plugin")
  ];

  preFixup = ''
    # Unknown CMake command "find_dependency".
    sed -i -e '/find_dependency(Protobuf CONFIG)/iinclude(CMakeFindDependencyMacro)' \
      $out/lib/cmake/google_cloud_cpp_googleapis/google_cloud_cpp_googleapis-config.cmake
  '';

  requiredSystemFeatures = [ "big-parallel" ];

  passthru.tests = {
    pkg-config = testers.hasPkgConfigModules {
      package = finalAttrs.finalPackage;
    };
    cmake-config = testers.hasCmakeConfigModules {
      package = finalAttrs.finalPackage;
    };
  };

  __structuredAttrs = true;

  meta = {
    license = lib.licenses.asl20;
    homepage = "https://github.com/googleapis/google-cloud-cpp";
    description = "C++ Idiomatic Clients for Google Cloud Platform services";
    changelog = "https://github.com/googleapis/google-cloud-cpp/blob/v${finalAttrs.version}/CHANGELOG.md";
    platforms = lib.platforms.linux ++ lib.platforms.darwin;
    maintainers = with lib.maintainers; [ cpcloud ];
    cmakeConfigModules = [
      "google_cloud_cpp_bigquery"
      "google_cloud_cpp_bigquery_mocks"
      # Missing google_cloud_cpp_opentelemetry CMake config
      # "google_cloud_cpp_bigtable"
      # "google_cloud_cpp_bigtable_mocks"
      "google_cloud_cpp_common"
      "google_cloud_cpp_googleapis"
      "google_cloud_cpp_grpc_utils"
      "google_cloud_cpp_iam"
      "google_cloud_cpp_iam_mocks"
      "google_cloud_cpp_iam_v2"
      "google_cloud_cpp_iam_v3"
      "google_cloud_cpp_logging"
      "google_cloud_cpp_logging_mocks"
      "google_cloud_cpp_logging_type"
      "google_cloud_cpp_mocks"
      "google_cloud_cpp_pubsub"
      "google_cloud_cpp_pubsub_mocks"
      "google_cloud_cpp_rest_internal"
      "google_cloud_cpp_rest_protobuf_internal"
      "google_cloud_cpp_spanner"
      "google_cloud_cpp_spanner_mocks"
      "google_cloud_cpp_storage"
      "google_cloud_cpp_universe_domain"
    ];
    pkgConfigModules = [
      "google_cloud_cpp_api_annotations_protos"
      "google_cloud_cpp_api_auth_protos"
      "google_cloud_cpp_api_backend_protos"
      "google_cloud_cpp_api_billing_protos"
      "google_cloud_cpp_api_client_protos"
      "google_cloud_cpp_api_config_change_protos"
      "google_cloud_cpp_api_consumer_protos"
      "google_cloud_cpp_api_context_protos"
      "google_cloud_cpp_api_control_protos"
      "google_cloud_cpp_api_distribution_protos"
      "google_cloud_cpp_api_documentation_protos"
      "google_cloud_cpp_api_endpoint_protos"
      "google_cloud_cpp_api_error_reason_protos"
      "google_cloud_cpp_api_field_behavior_protos"
      "google_cloud_cpp_api_field_info_protos"
      "google_cloud_cpp_api_http_protos"
      "google_cloud_cpp_api_httpbody_protos"
      "google_cloud_cpp_api_label_protos"
      "google_cloud_cpp_api_launch_stage_protos"
      "google_cloud_cpp_api_log_protos"
      "google_cloud_cpp_api_logging_protos"
      "google_cloud_cpp_api_metric_protos"
      "google_cloud_cpp_api_monitored_resource_protos"
      "google_cloud_cpp_api_monitoring_protos"
      "google_cloud_cpp_api_policy_protos"
      "google_cloud_cpp_api_quota_protos"
      "google_cloud_cpp_api_resource_protos"
      "google_cloud_cpp_api_routing_protos"
      "google_cloud_cpp_api_service_protos"
      "google_cloud_cpp_api_source_info_protos"
      "google_cloud_cpp_api_system_parameter_protos"
      "google_cloud_cpp_api_usage_protos"
      "google_cloud_cpp_api_visibility_protos"
      "google_cloud_cpp_bigquery"
      "google_cloud_cpp_bigquery_mocks"
      "google_cloud_cpp_bigquery_protos"
      "google_cloud_cpp_bigtable"
      "google_cloud_cpp_bigtable_mocks"
      "google_cloud_cpp_bigtable_protos"
      "google_cloud_cpp_cloud_bigquery_protos"
      "google_cloud_cpp_cloud_common_common_protos"
      "google_cloud_cpp_cloud_extended_operations_protos"
      "google_cloud_cpp_cloud_location_locations_protos"
      "google_cloud_cpp_cloud_orgpolicy_v1_orgpolicy_protos"
      "google_cloud_cpp_common"
      "google_cloud_cpp_grpc_utils"
      "google_cloud_cpp_iam"
      "google_cloud_cpp_iam_credentials_v1_common_protos"
      "google_cloud_cpp_iam_credentials_v1_iamcredentials_protos"
      "google_cloud_cpp_iam_mocks"
      "google_cloud_cpp_iam_protos"
      "google_cloud_cpp_iam_v1_iam_policy_protos"
      "google_cloud_cpp_iam_v1_options_protos"
      "google_cloud_cpp_iam_v1_policy_protos"
      "google_cloud_cpp_iam_v1_resource_policy_member_protos"
      "google_cloud_cpp_iam_v2_protos"
      "google_cloud_cpp_iam_v3_protos"
      "google_cloud_cpp_logging"
      "google_cloud_cpp_logging_mocks"
      "google_cloud_cpp_logging_protos"
      "google_cloud_cpp_logging_type_protos"
      "google_cloud_cpp_logging_type_type_protos"
      "google_cloud_cpp_longrunning_operations_protos"
      "google_cloud_cpp_mocks"
      "google_cloud_cpp_pubsub"
      "google_cloud_cpp_pubsub_mocks"
      "google_cloud_cpp_pubsub_protos"
      "google_cloud_cpp_rest_internal"
      "google_cloud_cpp_rest_protobuf_internal"
      "google_cloud_cpp_rpc_code_protos"
      "google_cloud_cpp_rpc_context_attribute_context_protos"
      "google_cloud_cpp_rpc_error_details_protos"
      "google_cloud_cpp_rpc_status_protos"
      "google_cloud_cpp_spanner"
      "google_cloud_cpp_spanner_mocks"
      "google_cloud_cpp_spanner_protos"
      "google_cloud_cpp_storage"
      "google_cloud_cpp_type_calendar_period_protos"
      "google_cloud_cpp_type_color_protos"
      "google_cloud_cpp_type_date_protos"
      "google_cloud_cpp_type_datetime_protos"
      "google_cloud_cpp_type_dayofweek_protos"
      "google_cloud_cpp_type_decimal_protos"
      "google_cloud_cpp_type_expr_protos"
      "google_cloud_cpp_type_fraction_protos"
      "google_cloud_cpp_type_interval_protos"
      "google_cloud_cpp_type_latlng_protos"
      "google_cloud_cpp_type_localized_text_protos"
      "google_cloud_cpp_type_money_protos"
      "google_cloud_cpp_type_month_protos"
      "google_cloud_cpp_type_phone_number_protos"
      "google_cloud_cpp_type_postal_address_protos"
      "google_cloud_cpp_type_quaternion_protos"
      "google_cloud_cpp_type_timeofday_protos"
      "google_cloud_cpp_universe_domain"
      "googleapis"
    ];

  };
})

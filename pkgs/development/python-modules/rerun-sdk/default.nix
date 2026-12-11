{
  lib,
  stdenv,
  pkgs,
  buildPythonPackage,
  rerun,

  # nativeBuildInputs
  rustPlatform,

  # dependencies
  attrs,
  numpy,
  pillow,
  psutil,
  pyarrow,
  typing-extensions,

  # tests
  av,
  datafusion,
  gitMinimal,
  inline-snapshot,
  polars,
  pytestCheckHook,
  rerun-notebook,
  semver,
  syrupy,
  tomli,
  torch,
<<<<<<< HEAD
<<<<<<< HEAD
=======
<<<<<<< HEAD
=======
  torchcodec,
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
  torchcodec,
=======
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
  torchvision,
}:

buildPythonPackage {
  pname = "rerun-sdk";
  pyproject = true;

  inherit (rerun)
    src
    version
    cargoDeps
    ;

  postPatch =
    (rerun.postPatch or "")

    # error: failed to parse contents of PYO3_CONFIG_FILE
    #
    # The pyo3 config file is supposed to be generated beforehand by invoking pixi.
    # As the only goal of this file is to enhance build caching, it is not worth bothering with it.
    # See https://github.com/rerun-io/rerun/blob/0.29.0/BUILD.md#pythonpyo3-configuration-important
    + ''
      substituteInPlace .cargo/config.toml \
        --replace-fail \
          "PYO3_CONFIG_FILE" \
          "# PYO3_CONFIG_FILE"
    ''

    # `lance-linalg` (reachable only through `rerun_py`'s `re_server` "lance" feature, hence the
    # plain `rerun` CLI is unaffected) has AVX-512 VNNI u8-distance kernels that call
    # `_mm512_dpbusd_epi32`.
    # With the current toolchain, stdarch's signature for that intrinsic mismatches LLVM's
    # `llvm.x86.avx512.vpdpbusd.512`, so the crate fails to compile.
    # Drop the AVX-512 VNNI dispatch branch: the kernels then become dead code (their module is
    # crate-private and otherwise only used from `#[cfg(test)]`, which is not built for
    # dependencies), so they are never codegen'd and runtime dispatch falls back to the equivalent
    # AVX2 / scalar kernels.
    + ''
      lanceDistance="$cargoDepsCopy/source-registry-0/lance-linalg-10.0.0/src/distance"

      substituteInPlace "$lanceDistance/dot_u8.rs" \
        --replace-fail "return |a, b| unsafe { x86::dot_u8_avx512_vnni(a, b) };" ""

      substituteInPlace "$lanceDistance/l2_u8.rs" \
        --replace-fail "return |a, b| unsafe { x86::l2_u8_avx512_vnni(a, b) };" ""

      substituteInPlace "$lanceDistance/cosine_u8.rs" \
        --replace-fail "return |a, b| unsafe { x86::cosine_u8_accum_avx512_vnni(a, b) };" ""
    '';

  nativeBuildInputs = [
    pkgs.pkg-config
    pkgs.protobuf # for protoc
    rerun
    rustPlatform.cargoSetupHook
    rustPlatform.maturinBuildHook
  ];

  buildInputs = [
<<<<<<< HEAD
<<<<<<< HEAD
=======
<<<<<<< HEAD
=======
    pkgs.aws-lc
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
    pkgs.aws-lc
=======
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
    # zstd-sys is told to use the system zstd by the cargo setup hook (`ZSTD_SYS_USE_PKG_CONFIG`)
    pkgs.zstd
  ];

  dependencies = [
    attrs
    numpy
    pillow
    psutil
    pyarrow
    typing-extensions
  ];

  buildAndTestSubdir = "rerun_py";

  pythonImportsCheck = [ "rerun" ];

  nativeCheckInputs = [
    av
    datafusion
    gitMinimal
    inline-snapshot
    polars
    pytestCheckHook
    rerun-notebook
    semver
    syrupy
    tomli
    torch
<<<<<<< HEAD
<<<<<<< HEAD
=======
<<<<<<< HEAD
=======
    torchcodec
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
    torchcodec
=======
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
    torchvision
  ];

  inherit (rerun) addDlopenRunpaths addDlopenRunpathsPhase;
  postPhases = lib.optionals stdenv.hostPlatform.isLinux [ "addDlopenRunpathsPhase" ];

  pytestFlags = [
    # Some checked-in `.ambr` entries belong to tests skipped below (and to tests upstream has since
    # removed). syrupy fails the whole session over unused snapshots by default.
    "--snapshot-warn-unused"
  ];

  disabledTests = [
    # RuntimeError: MP4 error: MP4 demux: MP4 error: file contains a box with a larger size than it
    "test_asset_mode_timeline_type_timestamp_applies_to_index_chunk"
    "test_custom_entity_path_applies_to_every_chunk"
    "test_default_mode_produces_video_stream_chunks"
    "test_default_timeline_type"
    "test_optimize_only_coarsens_the_readers_gop_partition"
    "test_output_codec_same_as_source_stays_on_the_direct_path"
    "test_stream_mode_chunk_by_gop_false_emits_one_sample_per_chunk"
    "test_stream_mode_chunk_by_gop_true_packs_multiple_samples"
    "test_timeline_aliases"
    "test_timeline_type_timestamp_produces_timestamp_typed_column"

    # ConnectionError: Connection: connecting to server: transport error
    "test_batch_shape"
    "test_catalog_client_accepts_http_url"
<<<<<<< HEAD
<<<<<<< HEAD
    "test_default_storage_directory"
    "test_isolated_streams"
=======
<<<<<<< HEAD
<<<<<<< HEAD
    "test_default_storage_directory"
    "test_isolated_streams"
=======
=======
=======
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
    "test_chunk_iterator_failure_does_not_register"
    "test_dataloader_samples_curated_spans"
    "test_default_storage_directory"
    "test_isolated_streams"
    "test_kept_and_excluded_spans_narrow_a_curation"
    "test_optimized_chunks_embed_segment_id"
<<<<<<< HEAD
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
=======
    "test_default_storage_directory"
    "test_isolated_streams"
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
    "test_roundtrip_parity"
    "test_send_dataframe_roundtrip"
    "test_server_ephemeral_port"
    "test_server_failed_table_creation_does_not_leak_entry"
    "test_server_version_info"
    "test_server_with_dataset_files"
    "test_server_with_dataset_prefix"
    "test_server_with_multiple_datasets"
<<<<<<< HEAD
<<<<<<< HEAD
    "test_span_table_to_curation_loads_images_and_skips_missing_values"
=======
<<<<<<< HEAD
<<<<<<< HEAD
    "test_span_table_to_curation_loads_images_and_skips_missing_values"
=======
=======
=======
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
    "test_span_inputs_match_the_curation_timeline_and_type"
    "test_span_table_to_curation_loads_images_and_skips_missing_values"
    "test_write_chunk_store_kind"
    "test_write_chunks_requires_id_and_rejects_empty_stream"
<<<<<<< HEAD
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
=======
    "test_span_table_to_curation_loads_images_and_skips_missing_values"
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)

    # AttributeError: 'datetime.datetime' object has no attribute 'value'
    "test_lenses_time_extraction"

    # av.InvalidDataError: the mp4 asset is a Git LFS pointer, not the real
    # video (rerun.src is fetched without fetchLFS).
    "test_collect_optimize_video_stream_summary"

    # AssertionError: the Git LFS pointer mp4 asset fails to demux before the
    # expected "FFmpeg executable not found" error can be raised, so the
    # pytest.raises regex does not match (rerun.src is fetched without fetchLFS).
    "test_b_frames_without_ffmpeg_reports_missing_ffmpeg"

    # RuntimeError: MP4 error: MP4 demux: MP4 error: ftyp not found. The mp4 asset is a Git LFS
    # pointer, not the real video (rerun.src is fetched without fetchLFS).
    "test_info_counts_gops"
    "test_info_describes_the_source_file"
    "test_info_ignores_the_reader_configuration"
    "test_info_keyframes_match_the_stream"
    "test_info_of_a_b_frame_source_needs_no_ffmpeg"
  ];

  disabledTestPaths = [
    # av.InvalidDataError: every test builds its recording from the mp4 asset, which is a Git LFS
    # pointer, not the real video (rerun.src is fetched without fetchLFS).
    "rerun_py/tests/integration/test_dataloader_video.py"

    # ConnectionError: Connection: connecting to server: transport error
    "rerun_py/tests/integration/test_dataloader_video_codecs.py"

    # The headless viewer panics: "No graphics adapter was found for the enabled graphics backends"
    "rerun_py/tests/integration/test_headless_viewer.py"

    # ValueError: Failed to read a metadata table: Parquet error: Invalid Parquet file. The
    # LeRobot fixture's .parquet files are Git LFS pointer files, not real binaries (rerun.src is
    # fetched without fetchLFS).
    "rerun_py/tests/integration/test_lerobot_reader.py"

    # RuntimeError: MCAP error: Bad magic number. The .mcap test assets are
    # Git LFS pointer files, not real binaries (rerun.src is fetched without
    # fetchLFS).
    "rerun_py/tests/integration/test_mcap_reader.py"

    # RuntimeError: Failed to open the HDF5 file: HDF5 format error: HDF5
    # signature not found. The .h5 test assets are Git LFS pointer files, not
    # real binaries (rerun.src is fetched without fetchLFS).
    "rerun_py/tests/integration/test_hdf5_reader.py"

    # ModuleNotFoundError: No module named '...'. The module sits next to the test file, which is
    # not on `sys.path` as `scripts/ci` has no `__init__.py`.
    "scripts/ci/check_test_targets_test.py"
    "scripts/ci/mdlint_test.py"
<<<<<<< HEAD
<<<<<<< HEAD
    "scripts/ci/test_numpy1.py"
=======
<<<<<<< HEAD
    "scripts/ci/test_numpy1.py"
=======
    "scripts/ci/test_lerobot.py"
    "scripts/ci/test_wheel_extra.py"
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
    "scripts/ci/test_lerobot.py"
    "scripts/ci/test_wheel_extra.py"
=======
    "scripts/ci/test_numpy1.py"
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)

    # "fixture 'benchmark' not found"
    "tests/python/log_benchmark/test_log_benchmark.py"
    "tests/python/log_benchmark/test_micro_benchmark.py"

    # ValueError: Failed to start Rerun server: Error loading RRD: couldn't decode "/build/source/tests/assets/rrd/dataset/file4.rrd"
    "rerun_py/tests/e2e_redap_tests"

    # ConnectionError: connecting to server: transport error (Connection)
    "rerun_py/tests/unit/test_dataloader_source.py"

    # RuntimeError: Failed to load URDF file: No elements found. `so100.urdf` is a Git LFS
    # pointer file, not the real model (rerun.src is fetched without fetchLFS).
    "rerun_py/tests/unit/test_urdf_tree.py"
  ];

  __darwinAllowLocalNetworking = true;

  meta = {
    description = "Python bindings for `rerun` (an interactive visualization tool for stream data)";
    inherit (rerun.meta)
      changelog
      homepage
      license
      maintainers
      ;
    mainProgram = "rerun";
  };
}

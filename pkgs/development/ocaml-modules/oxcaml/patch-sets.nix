# oxcaml/opam-repository patches, one entry per recipe, generated from its opam files.
{
  ppxlib_ast = {
    dir = "ppxlib_ast/ppxlib_ast.0.39.0+ox";
    patches = [
      "dune.patch"
      "location_check.ml.patch"
      "ppxlib+ast+ast.ml.patch"
      "ppxlib+ast+ast_helper_lite.ml.patch"
      "ppxlib+ast+ast_helper_lite.mli.patch"
      "ppxlib+ast+location_error.ml.patch"
      "ppxlib+ast+location_error.mli.patch"
      "ppxlib+ast+supported_version+supported_version.ml.patch"
      "ppxlib+ast+versions.ml.patch"
      "ppxlib+ast+versions.mli.patch"
      "ppxlib+astlib+ast_414.ml.patch"
      "ppxlib+astlib+ast_500.ml.patch"
      "ppxlib+astlib+ast_999.ml.patch"
      "ppxlib+astlib+ast_metadata.mli.patch"
      "ppxlib+astlib+astlib.ml.patch"
      "ppxlib+astlib+cinaps+astlib_cinaps_helpers.ml.patch"
      "ppxlib+astlib+config+gen.ml.patch"
      "ppxlib+astlib+keyword.ml.patch"
      "ppxlib+astlib+keyword.mli.patch"
      "ppxlib+astlib+location.ml.patch"
      "ppxlib+astlib+longident.ml.patch"
      "ppxlib+astlib+longident.mli.patch"
      "ppxlib+astlib+longident_504.ml.patch"
      "ppxlib+astlib+longident_504.mli.patch"
      "ppxlib+astlib+migrate_500_999.ml.patch"
      "ppxlib+astlib+migrate_999_500.ml.patch"
      "ppxlib+astlib+parse.mli.patch"
      "ppxlib+astlib+pprintast.ml.patch"
      "ppxlib+astlib+pprintast.mli.patch"
      "ppxlib+astlib+stdlib0.ml.patch"
      "ppxlib+doc+writing-ppxs.mld.patch"
      "ppxlib+metaquot+ppxlib_metaquot.ml.patch"
      "ppxlib+runner_as_ppx+ppxlib_runner_as_ppx.ml.patch"
      "ppxlib+src+ast_builder.ml.patch"
      "ppxlib+src+ast_builder.mli.patch"
      "ppxlib+src+ast_builder_intf.ml.patch"
      "ppxlib+src+ast_pattern.ml.patch"
      "ppxlib+src+ast_pattern.mli.patch"
      "ppxlib+src+ast_traverse.ml.patch"
      "ppxlib+src+attribute.ml.patch"
      "ppxlib+src+attribute.mli.patch"
      "ppxlib+src+cinaps+ppxlib_cinaps_helpers.ml.patch"
      "ppxlib+src+code_matcher.ml.patch"
      "ppxlib+src+code_matcher.mli.patch"
      "ppxlib+src+common.ml.patch"
      "ppxlib+src+common.mli.patch"
      "ppxlib+src+context_free.ml.patch"
      "ppxlib+src+context_free.mli.patch"
      "ppxlib+src+deriving.ml.patch"
      "ppxlib+src+deriving.mli.patch"
      "ppxlib+src+driver.ml.patch"
      "ppxlib+src+driver.mli.patch"
      "ppxlib+src+extension.ml.patch"
      "ppxlib+src+gen+gen_ast_builder.ml.patch"
      "ppxlib+src+gen+gen_ast_pattern.ml.patch"
      "ppxlib+src+gen+import.ml.patch"
      "ppxlib+src+ignore_unused_warning.ml.patch"
      "ppxlib+src+location.ml.patch"
      "ppxlib+src+location.mli.patch"
      "ppxlib+src+longident.ml.patch"
      "ppxlib+src+longident.mli.patch"
      "ppxlib+src+name.ml.patch"
      "ppxlib+src+ppxlib.ml.patch"
      "ppxlib+src+utils.mli.patch"
      "ppxlib+stdppx+stdppx.ml.patch"
      "ppxlib+traverse+ppxlib_traverse.ml.patch"
      "utils.ml.patch"
    ];
  };
  ppxlib = {
    dir = "ppxlib/ppxlib.0.39.0+ox";
    patches = [
      "dune.patch"
      "location_check.ml.patch"
      "ppxlib+ast+ast.ml.patch"
      "ppxlib+ast+ast_helper_lite.ml.patch"
      "ppxlib+ast+ast_helper_lite.mli.patch"
      "ppxlib+ast+location_error.ml.patch"
      "ppxlib+ast+location_error.mli.patch"
      "ppxlib+ast+supported_version+supported_version.ml.patch"
      "ppxlib+ast+versions.ml.patch"
      "ppxlib+ast+versions.mli.patch"
      "ppxlib+astlib+ast_414.ml.patch"
      "ppxlib+astlib+ast_500.ml.patch"
      "ppxlib+astlib+ast_999.ml.patch"
      "ppxlib+astlib+ast_metadata.mli.patch"
      "ppxlib+astlib+astlib.ml.patch"
      "ppxlib+astlib+cinaps+astlib_cinaps_helpers.ml.patch"
      "ppxlib+astlib+config+gen.ml.patch"
      "ppxlib+astlib+keyword.ml.patch"
      "ppxlib+astlib+keyword.mli.patch"
      "ppxlib+astlib+location.ml.patch"
      "ppxlib+astlib+longident.ml.patch"
      "ppxlib+astlib+longident.mli.patch"
      "ppxlib+astlib+longident_504.ml.patch"
      "ppxlib+astlib+longident_504.mli.patch"
      "ppxlib+astlib+migrate_500_999.ml.patch"
      "ppxlib+astlib+migrate_999_500.ml.patch"
      "ppxlib+astlib+parse.mli.patch"
      "ppxlib+astlib+pprintast.ml.patch"
      "ppxlib+astlib+pprintast.mli.patch"
      "ppxlib+astlib+stdlib0.ml.patch"
      "ppxlib+doc+writing-ppxs.mld.patch"
      "ppxlib+metaquot+ppxlib_metaquot.ml.patch"
      "ppxlib+runner_as_ppx+ppxlib_runner_as_ppx.ml.patch"
      "ppxlib+src+ast_builder.ml.patch"
      "ppxlib+src+ast_builder.mli.patch"
      "ppxlib+src+ast_builder_intf.ml.patch"
      "ppxlib+src+ast_pattern.ml.patch"
      "ppxlib+src+ast_pattern.mli.patch"
      "ppxlib+src+ast_traverse.ml.patch"
      "ppxlib+src+attribute.ml.patch"
      "ppxlib+src+attribute.mli.patch"
      "ppxlib+src+cinaps+ppxlib_cinaps_helpers.ml.patch"
      "ppxlib+src+code_matcher.ml.patch"
      "ppxlib+src+code_matcher.mli.patch"
      "ppxlib+src+common.ml.patch"
      "ppxlib+src+common.mli.patch"
      "ppxlib+src+context_free.ml.patch"
      "ppxlib+src+context_free.mli.patch"
      "ppxlib+src+deriving.ml.patch"
      "ppxlib+src+deriving.mli.patch"
      "ppxlib+src+driver.ml.patch"
      "ppxlib+src+driver.mli.patch"
      "ppxlib+src+extension.ml.patch"
      "ppxlib+src+gen+gen_ast_builder.ml.patch"
      "ppxlib+src+gen+gen_ast_pattern.ml.patch"
      "ppxlib+src+gen+import.ml.patch"
      "ppxlib+src+ignore_unused_warning.ml.patch"
      "ppxlib+src+location.ml.patch"
      "ppxlib+src+location.mli.patch"
      "ppxlib+src+longident.ml.patch"
      "ppxlib+src+longident.mli.patch"
      "ppxlib+src+name.ml.patch"
      "ppxlib+src+ppxlib.ml.patch"
      "ppxlib+src+utils.mli.patch"
      "ppxlib+stdppx+stdppx.ml.patch"
      "ppxlib+traverse+ppxlib_traverse.ml.patch"
      "utils.ml.patch"
    ];
  };
  re = {
    dir = "re/re.1.14.0+ox1";
    patches = [
      "re+lib+ast.ml.patch"
      "re+lib+ast.mli.patch"
      "re+lib+automata.ml.patch"
      "re+lib+automata.mli.patch"
      "re+lib+bit_vector.mli.patch"
      "re+lib+category.mli.patch"
      "re+lib+color_map.mli.patch"
      "re+lib+compile.ml.patch"
      "re+lib+compile.mli.patch"
      "re+lib+core.mli.patch"
      "re+lib+cset.ml.patch"
      "re+lib+cset.mli.patch"
      "re+lib+dense_map.ml.patch"
      "re+lib+dense_map.mli.patch"
      "re+lib+emacs.mli.patch"
      "re+lib+fmt.mli.patch"
      "re+lib+glob.mli.patch"
      "re+lib+group.mli.patch"
      "re+lib+hash_set.ml.patch"
      "re+lib+hash_set.mli.patch"
      "re+lib+iarray.ml.patch"
      "re+lib+import.ml.patch"
      "re+lib+mark_infos.ml.patch"
      "re+lib+mark_infos.mli.patch"
      "re+lib+parse_buffer.mli.patch"
      "re+lib+pcre.ml.patch"
      "re+lib+pcre.mli.patch"
      "re+lib+perl.mli.patch"
      "re+lib+pmark.ml.patch"
      "re+lib+pmark.mli.patch"
      "re+lib+posix.mli.patch"
      "re+lib+posix_class.mli.patch"
      "re+lib+re.ml.patch"
      "re+lib+replace.mli.patch"
      "re+lib+slice.mli.patch"
      "re+lib+view.mli.patch"
      "re+lib_test+expect+re_tests.ml.patch"
      "re+lib_test+expect+test_partial.ml.patch"
      "re+lib_test+expect+test_pcre.ml.patch"
      "re+lib_test+expect+test_pcre_split.ml.patch"
      "re+lib_test+expect+test_re.ml.patch"
      "re+lib_test+re_private.ml.patch"
    ];
  };
  js_of_ocaml_compiler = {
    dir = "js_of_ocaml-compiler/js_of_ocaml-compiler.6.4.1+ox";
    patches = [
      "runtime-compat.patch"
    ];
  };
  gen_js_api = {
    dir = "gen_js_api/gen_js_api.1.1.7+ox";
    patches = [
      "gen-js-api+ppx-driver+gen_js_api_ppx_driver.ml.patch"
      "gen-js-api+ppx-lib+gen_js_api_ppx.ml.patch"
      "gen-js-api+unsafe_multidomain_alert.patch"
      "gen-js-api-ast.patch"
      "dune.patch"
    ];
  };
  ojs = {
    dir = "ojs/ojs.1.1.7+ox";
    patches = [
      "gen-js-api+ppx-driver+gen_js_api_ppx_driver.ml.patch"
      "gen-js-api+ppx-lib+gen_js_api_ppx.ml.patch"
      "gen-js-api+unsafe_multidomain_alert.patch"
      "gen-js-api-ast.patch"
      "dune.patch"
    ];
  };
  sedlex = {
    dir = "sedlex/sedlex.3.7+ox";
    patches = [
      "sedlex+syntax+ppx_sedlex.ml.patch"
    ];
  };
  notty_community = {
    dir = "notty-community/notty-community.0.2.4+ox3";
    patches = [
      "notty-disable_unsafe_multidomain.patch"
      "notty-use_correct_newline_escape_code_and_stop_clearing_the_last_text_element_of_a_line.patch"
      "notty-different_kinds_of_cursors.patch"
      "notty-use_newline_instead_of_cursor_nextline_for_emacs_support.patch"
      "notty-expose_fast_tty_width.patch"
      "notty-do_not_send_clear_eol_on_full_lines.patch"
      "notty-ctrl_backspace.patch"
      "notty-reset-cursor-on-release.patch"
      "notty-line_based_diffing_and_patching.patch"
      "notty-defensively-ignore-corrupted-x10-vscode-mouse-codes.patch"
      "notty-portabilize_notty_unix.patch"
      "notty-add_href_support.patch"
      "notty-default_color.patch"
      "notty-set_save_and_restore_title.patch"
      "notty-synchronized_output.patch"
      "notty-expose-Text.graphemes.patch"
      "notty-vs16_makes_characters_look_like_emojis.patch"
      "notty-expose_operation_intermediate_representation.patch"
      "notty-dynamic_mouse_reporting.patch"
      "notty-hover_events.patch"
      "notty-tail_recursive_concatm.patch"
      "dune.patch"
      "lwt.patch"
    ];
  };
  uutf = {
    dir = "uutf/uutf.1.0.4+ox";
    patches = [
      "uutf-locals.patch"
      "uutf-portable.patch"
    ];
  };
  zarith = {
    dir = "zarith/zarith.1.14+ox1";
    patches = [
      "zarith+src+q.ml.patch"
      "zarith+src+q.mli.patch"
      "zarith+src+z.ml.patch"
      "zarith+src+z.mli.patch"
    ];
  };
  findlib = {
    dir = "ocamlfind/ocamlfind.1.9.8+ox";
    patches = [
      "oxcaml-ocamlfind.patch"
    ];
  };
  ocamlbuild = {
    dir = "ocamlbuild/ocamlbuild.0.16.1+ox";
    patches = [
      "flambda2.patch"
    ];
  };
  ocaml_compiler_libs = {
    dir = "ocaml-compiler-libs/ocaml-compiler-libs.v0.17.0+ox1";
    patches = [
      "version.patch"
    ];
  };
  yojson = {
    dir = "yojson/yojson.2.2.2+ox";
    patches = [
      "oxcaml-yojson.patch"
    ];
  };
  lwt = {
    dir = "lwt/lwt.6.0.0+ox";
    patches = [
      "oxcaml.patch"
    ];
  };
  topkg = {
    dir = "topkg/topkg.1.1.1+ox";
    patches = [
      "topkg_string.patch"
    ];
  };
  spawn = {
    dir = "spawn/spawn.v0.17.0+ox";
    patches = [
      "spawn+src+spawn.ml.patch"
      "spawn+src+spawn.mli.patch"
    ];
  };
  angstrom = {
    dir = "angstrom/angstrom.0.16.1+ox1";
    patches = [
      "angstrom.patch"
      "angstrom-portability.patch"
      "angstrom-local-args.patch"
      "dune.patch"
      "test.patch"
    ];
  };
  bigstringaf = {
    dir = "bigstringaf/bigstringaf.0.10.0+ox";
    patches = [
      "bigstringaf.patch"
      "test.patch"
    ];
  };
  faraday = {
    dir = "faraday/faraday.0.8.2+ox1";
    patches = [
      "faraday-0.patch"
      "faraday-1.patch"
      "faraday-2.patch"
    ];
  };
  basement = {
    dir = "basement/basement.v0.18~preview.133.03+642";
    patches = [
      "fix-macos-include-order.patch"
    ];
  };
  incremental = {
    dir = "incremental/incremental.v0.18~preview.133.03+642";
    patches = [
      "macos.patch"
    ];
  };
}

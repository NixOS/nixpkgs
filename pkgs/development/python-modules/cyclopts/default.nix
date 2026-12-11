{
  lib,
  stdenv,
  attrs,
  buildPythonPackage,
  docstring-parser,
  fetchFromGitHub,
  bash,
  fish,
  hatch-vcs,
  hatchling,
  markdown,
  mkdocs,
  pexpect,
  pydantic,
  pymdown-extensions,
  pytest-cov-stub,
  pytest-mock,
  pytestCheckHook,
  pyyaml,
  rich,
  rich-rst,
  sphinx,
  syrupy,
  trio,
  zsh,
}:

buildPythonPackage (finalAttrs: {
  pname = "cyclopts";
<<<<<<< HEAD
<<<<<<< HEAD
  version = "5.7.3";
=======
<<<<<<< HEAD
  version = "5.7.3";
=======
  version = "5.7.5";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
  version = "5.7.5";
=======
  version = "5.7.3";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
  pyproject = true;

  src = fetchFromGitHub {
    owner = "BrianPugh";
    repo = "cyclopts";
    tag = "v${finalAttrs.version}";
<<<<<<< HEAD
<<<<<<< HEAD
    hash = "sha256-GgWFb0bQ//E3eInNCC8TKU1L4d/hoFDLDQ+edNhYl8M=";
=======
<<<<<<< HEAD
    hash = "sha256-GgWFb0bQ//E3eInNCC8TKU1L4d/hoFDLDQ+edNhYl8M=";
=======
    hash = "sha256-u9cDvD5/soRwyNpgnfWhw8qTk1W0keTTGm+fe+Le2Uc=";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
    hash = "sha256-u9cDvD5/soRwyNpgnfWhw8qTk1W0keTTGm+fe+Le2Uc=";
=======
    hash = "sha256-GgWFb0bQ//E3eInNCC8TKU1L4d/hoFDLDQ+edNhYl8M=";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
  };

  pythonRelaxDeps = [ "rich-rst" ];

  build-system = [
    hatchling
    hatch-vcs
  ];

  dependencies = [
    attrs
    docstring-parser
    rich
    rich-rst
  ];

  optional-dependencies = {
    trio = [ trio ];
    yaml = [ pyyaml ];
    mkdocs = [
      mkdocs
      markdown
      pymdown-extensions
    ];
  };

  nativeCheckInputs = [
    pexpect
    pydantic
    pytest-cov-stub
    pytest-mock
    pytestCheckHook
    syrupy

    # integrations
    sphinx
    bash
    fish
    zsh
  ]
  ++ lib.flatten (builtins.attrValues finalAttrs.passthru.optional-dependencies);

  pythonImportsCheck = [ "cyclopts" ];

  disabledTests = [
    # Building docs
    "build_succeeds"
    # timeouts under heavy concurrency
    "test_behavior[zsh-root-subcommands]"
    "test_behavior[zsh-subcommand-prefix]"
    "test_path_completion_action"
    "test_requires_equals_eq_form_value_completion"
    # zsh completion in the build sandbox returns the completion cancel
    # character instead of the candidates
    "test_e2e_option_value[zsh"
    "test_e2e_option_value_prefix[zsh"
    "test_e2e_descriptions[zsh"
    "test_e2e_subcommand_named_like_path_executable[zsh"
    "test_e2e_eq_form_option_value[zsh"
    "test_e2e_dependent_completion[zsh"
    "test_e2e_wire_protocol_forward_compat[zsh"
    "test_e2e_default_completer_positional_with_subcommands[zsh"
  ];

  meta = {
    description = "Module to create CLIs based on Python type hints";
    homepage = "https://github.com/BrianPugh/cyclopts";
    changelog = "https://github.com/BrianPugh/cyclopts/releases/tag/${finalAttrs.src.tag}";
    license = lib.licenses.asl20;
    maintainers = with lib.maintainers; [
      fab
      PerchunPak
    ];
  };
})

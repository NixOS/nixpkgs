import json
import re
import xml.parsers.expat as expat
from html.entities import name2codepoint
from pathlib import Path

import pytest
from nixos_render_docs.manual import HTMLConverter, HTMLParameters
<<<<<<< HEAD
<<<<<<< HEAD
=======
<<<<<<< HEAD
=======
from nixos_render_docs.redirects import Redirects
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
from nixos_render_docs.redirects import Redirects
=======
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)


def _parse_xhtml(text: str) -> None:
    parser = expat.ParserCreate()
    # Use offline html entity definitions
    # and enble to use them (XML_PARAM_ENTITY_PARSING_ALWAYS)
    parser.UseForeignDTD(True)
    parser.SetParamEntityParsing(expat.XML_PARAM_ENTITY_PARSING_ALWAYS)

    def external_entity_ref(context: str | None, base: str | None,
                            system_id: str | None, public_id: str | None) -> int:
        sub = parser.ExternalEntityParserCreate(context)
        sub.Parse("".join(f'<!ENTITY {name} "&#{cp};">'
                          for name, cp in name2codepoint.items()), True)
        return 1

    parser.ExternalEntityRefHandler = external_entity_ref
    parser.Parse(text, True)


def _build(tmp_path: Path, sidebar_depth: int = 2, sidebar_open: frozenset[str] = frozenset()) -> str:
    (tmp_path / "part.md").write_text(
        "# Build helpers {#part-builders}\n\n" # -> h2
        "```{=include=} chapters\nchapter.md\n```\n"
    )
    (tmp_path / "chapter.md").write_text(
        "# Fixed-point arguments {#chap-fpa}\n\n" # -> h2
        "Intro.\n\n"
        "## First section {#sec-first}\n\n" # -> h3
        "Body.\n\n"
        "### A subsection {#sub-a}\n\n"
        "Deep.\n\n"
        "#### Deeper {#d4}\n\n"
        "More.\n\n"
        "##### Deepest {#d5}\n\n"
        "Most.\n"
    )
    (tmp_path / "index.md").write_text(
        "# Test manual {#book-test}\n\n" # -> h1 (book title)
        "## Version 1\n\n" # -> h2
        "```{=include=} parts\npart.md\n```\n"
    )
    out = tmp_path / "out"
    out.mkdir(exist_ok=True)
    conv = HTMLConverter(
        "1.0.0",
        HTMLParameters("test-gen", [], [], sidebar_depth, Path("media")),
        {},
    )
    conv.convert(tmp_path / "index.md", out / "index.html")
    return (out / "index.html").read_text()


def test_single_h1_and_flat_heading_levels(tmp_path: Path) -> None:
    html = _build(tmp_path)
    # There should be only one h1 on an html for acessibility and semantic reasons
    assert html.count("<h1") == 1
    assert '<h1 class="title">' in html
    assert '<h2 id="part-builders" class="title"' in html
    assert '<h2 id="chap-fpa" class="title"' in html
    assert '<h3 id="sec-first" class="title"' in html
    assert '<h4 id="sub-a" class="title"' in html
    assert '<h5 id="d4" class="title"' in html
    assert '<h6 id="d5" class="title"' in html
    # nothing overflows the h6 ceiling.
    assert "<h7" not in html


def test_sidebar_is_collapsible_tree(tmp_path: Path) -> None:
    html = _build(tmp_path)
    assert '<nav id="manual-toc" class="toc-sidebar" popover="auto">' in html
    assert 'popovertarget="manual-toc"' in html  # the toggle button
    assert '<ol class="toc">' in html
    # Entries with children collapse into <details>; closed by default.
    assert "<details><summary>" in html
    assert "<details open>" not in html  # nothing opens without nav metadata
    # No more inline TOCs, this makes the output visually hard to parse
    assert "Table of Contents" not in html
    # Sidebar links to structural entries
    assert 'href="#part-builders"' in html
    assert 'href="#chap-fpa"' in html
    assert 'href="#sec-first"' in html


def test_nav_metadata_opens_selected_entries(tmp_path: Path) -> None:
    # the 'open' array expands a config group and an --infile heading.
    html = _render_with_config(
        tmp_path,
        {
            "items": [
                {"label": "Guides", "id": "guides", "children": [
                    {"id": "intro", "label": "Intro", "file": "intro.md"},
                ]},
            ],
            "open": ["guides", "manual-chap"],
        },
        {"intro.md": "# Introduction {#intro}\n\nBody.\n"},
        manual_chapter="# Manual chapter {#manual-chap}\n\n## Sub {#manual-sub}\n\nText.\n",
    )
    # the group opens by its own id. its link points at the child.
    assert '<details open><summary><a href="#intro">Guides</a>' in html
    assert '<details open><summary><a href="#manual-chap"' in html


def test_sidebar_depth_caps_the_tree(tmp_path: Path) -> None:
    # sub-a is h3 in a .chapter.md
    # with depth=3, it gets listed
    deep = _build(tmp_path, sidebar_depth=3)
    assert 'href="#sub-a"' in deep

    # with depth=2, its not listed
    shallow = _build(tmp_path, sidebar_depth=2)
    assert 'href="#sub-a"' not in shallow



def test_chunked_pages_carry_the_sidebar(tmp_path: Path) -> None:
    # the user may need to navigate
    # between different chunks
    # every chunk page carries the same sidebar entries
    # So navigation between chunks is possible
    (tmp_path / "chapter.md").write_text(
        "# Fixed-point arguments {#chap-fpa}\n\n"
        "Intro.\n\n"
        "## First section {#sec-first}\n\n"
        "Body.\n\n"
        "### A subsection {#sub-a}\n\n"
        "Deep.\n"
    )
    (tmp_path / "index.md").write_text(
        "# Test manual {#book-test}\n\n"
        "## Version 1\n\n"
        "```{=include=} chapters html:into-file=//chapter.html\nchapter.md\n```\n"
    )
    out = tmp_path / "out"
    out.mkdir(exist_ok=True)
    conv = HTMLConverter(
        "1.0.0",
        HTMLParameters("test-gen", [], [], 3, Path("media")),
        {},
    )
    conv.convert(tmp_path / "index.md", out / "index.html")
    chunk = (out / "chapter.html").read_text()
    assert '<nav id="manual-toc" class="toc-sidebar" popover="auto">' in chunk
    assert '<ol class="toc">' in chunk
    assert 'href="chapter.html#sec-first"' in chunk
    # All headings visible in the chunk sidebar
    assert '<h2 id="chap-fpa" class="title"' in chunk
    assert '<h3 id="sec-first" class="title"' in chunk
    assert '<h4 id="sub-a" class="title"' in chunk
    assert chunk.count("<h1") <= 1
    assert "Table of Contents" not in chunk


def test_output_is_well_formed_xhtml(tmp_path: Path) -> None:
    (tmp_path / "chapter.md").write_text(
        "# Fixed-point arguments {#chap-fpa}\n\n"
        "Intro.\n\n"
        "## First section {#sec-first}\n\n"
        "Body.\n"
    )
    (tmp_path / "index.md").write_text(
        "# Test manual {#book-test}\n\n"
        "## Version 1\n\n"
        "```{=include=} chapters html:into-file=//chapter.html\nchapter.md\n```\n"
    )
    out = tmp_path / "out"
    out.mkdir(exist_ok=True)
    conv = HTMLConverter(
        "1.0.0",
        HTMLParameters("test-gen", [], [], 3, Path("media")),
        {},
    )
    conv.convert(tmp_path / "index.md", out / "index.html")
    pages = sorted(out.glob("*.html"))
    # Test that pages produced orderly with into-file
    assert {p.name for p in pages} == {"index.html", "chapter.html"}
    for page in pages:
        _parse_xhtml(page.read_text())


_DEFAULT_INDEX = (
    "# Test manual {#book-test}\n\n"
    "## Version 1\n\n"
    "```{=include=} chapters\nmanual-chapter.md\n```\n"
)
_DEFAULT_MANUAL_CHAPTER = "# Manual chapter {#manual-chap}\n\nManual body.\n"


def _render_with_config(
    tmp_path: Path,
    config: object,
    files: dict[str, str],
    *,
    index: str = _DEFAULT_INDEX,
    manual_chapter: str = _DEFAULT_MANUAL_CHAPTER,
    sidebar_depth: int = 6,
) -> str:
    (tmp_path / "config.json").write_text(json.dumps(config))
    (tmp_path / "manual-chapter.md").write_text(manual_chapter)
    for name, content in files.items():
        path = tmp_path / name
        path.parent.mkdir(parents=True, exist_ok=True)
        path.write_text(content)

    (tmp_path / "index.md").write_text(index)
    out = tmp_path / "out"
    out.mkdir(exist_ok=True)

    conv = HTMLConverter(
        "1.0.0",
        HTMLParameters("test-gen", [], [], sidebar_depth, Path("media")),
        {},
        config_path=tmp_path / "config.json",
    )
    conv.convert(tmp_path / "index.md", out / "index.html")
    return (out / "index.html").read_text()


def test_config_content_renders_before_manual(tmp_path: Path) -> None:
    html = _render_with_config(
        tmp_path,
        {"items": [{"id": "intro", "label": "Intro", "file": "intro.md"}]},
        {"intro.md": "# Introduction {#intro}\n\nConfig intro body.\n"},
    )
    assert "Config intro body." in html
    assert "Manual body." in html
    assert html.index("Config intro body.") < html.index("Manual body.")


def test_config_grouping_node_is_sidebar_only(tmp_path: Path) -> None:
    html = _render_with_config(
        tmp_path,
        {
            "items": [
                {
                    "id": "guides", "label": "Guides", "children": [
                        {"id": "install", "label": "Install", "file": "install.md"},
                    ]
                }
            ]
        },
        {"install.md": "# Install {#install}\n\nInstall body.\n"},
    )
    # the group adds no heading and no anchor to the body.
    assert "Guides</h2>" not in html
    assert 'id="guides"' not in html
    # the child renders as a page.
    assert '<h2 id="install" class="title" >Install' in html
    assert "Install body." in html
    # the sidebar nests the child under the group.
    assert '<details><summary><a href="#install">Guides</a></summary>' in html
    assert '<a href="#install">Install</a>' in html


def test_config_leaf_derives_id_and_label_from_file(tmp_path: Path) -> None:
    # the sidebar link reuses the heading id. the label reuses the heading title.
    html = _render_with_config(
        tmp_path,
        {"items": [{"id": "intro", "file": "intro.md"}]},
        {"intro.md": "# Introduction {#intro}\n\nBody.\n"},
    )
    assert '<h2 id="intro" class="title" >Introduction' in html
    assert '<a href="#intro">Introduction</a>' in html


def test_config_leaf_label_differs_from_file_title(tmp_path: Path) -> None:
    html = _render_with_config(
        tmp_path,
        {
            "items": [
                {"id": "leaf1", "label": "Sidebar Label", "file": "leaf1.md"}
            ]
        },
        {"leaf1.md": "# File Title {#leaf1}\n\nBody.\n"},
    )
    assert '<h2 id="leaf1" class="title" >File Title' in html
    assert '<a href="#leaf1">Sidebar Label</a>' in html


def test_config_tree_nests_arbitrarily_deep(tmp_path: Path) -> None:
    html = _render_with_config(
        tmp_path,
        {
            "items": [
                {"id": "a", "label": "A", "children": [
                    {"id": "b", "label": "B", "children": [
                        {"id": "c", "label": "C", "file": "c.md"},
                    ]},
                ]}
            ]
        },
        {"c.md": "# C File {#leaf-c}\n\nDeep body.\n"},
    )
    # only the leaf renders a heading. the groups A and B add no anchor.
    assert '<h2 id="leaf-c" class="title"' in html
    assert 'id="ga"' not in html and 'id="gb"' not in html
    # the sidebar nests the groups.
    # every group links to its first descendant page, #leaf-c.
    assert '<details><summary><a href="#leaf-c">A</a></summary>' in html
    assert '<details><summary><a href="#leaf-c">B</a></summary>' in html
    assert '<a href="#leaf-c">C</a></li>' in html
    assert html.index('>A</a>') < html.index('>B</a>') < html.index('>C</a>')


def test_config_id_is_cross_referenceable(tmp_path: Path) -> None:
    html = _render_with_config(
        tmp_path,
        {
            "items": [{"id": "intro", "label": "Intro", "file": "intro.md"}]
        },
        {"intro.md": "# Introduction {#intro}\n\nBody.\n"},
        manual_chapter="# Manual chapter {#manual-chap}\n\nSee [](#intro).\n",
    )
    assert '<a class="xref" href="#intro"' in html
    assert ">Introduction</a>" in html


def test_duplicate_heading_id_fails(tmp_path: Path) -> None:
    with pytest.raises(RuntimeError) as excinfo:
        _render_with_config(
            tmp_path,
            {
                "items": [{"id": "dup", "label": "Dup", "file": "dup.md"}]
            },
            {"dup.md": "# Dup file {#dup}\n\nBody.\n"},
            manual_chapter="# Manual {#dup}\n\nBody.\n",
        )
    assert "duplicate id" in str(excinfo.value.__cause__)


<<<<<<< HEAD
<<<<<<< HEAD
=======
<<<<<<< HEAD
<<<<<<< HEAD
=======
=======
=======
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
def test_collected_locations(tmp_path: Path) -> None:
    (tmp_path / "index.md").write_text("\n".join([
        "# Manual {#manual}",
        "## Subtitle",
        "",
        "```{=include=} chapters html:into-file=//foo.html",
        "foo.md",
        "```",
    ]))

    (tmp_path / "foo.md").write_text("\n".join([
        "# Foo {#foo}",
        "## Bar {#bar}",
        # Identifiers the redirects check ignores, such as options, are left out
        "## Option {#opt-baz}",
    ]))

    redirects = Redirects(
        {
            "manual": ["index.html#manual"],
            "foo": ["foo.html#foo"],
            # A stale entry, as right after moving a section to another page, must not stop the output
            "bar": ["index.html#bar"],
        },
        "",
    )

    md = HTMLConverter("1.0.0", HTMLParameters("", [], [], 2, Path("")), {}, redirects)
    out = tmp_path / "out"
    out.mkdir()
    md.collect(tmp_path / "index.md", out / "index.html")

    assert list(out.iterdir()) == []
    assert md.locations == {
        "manual": "index.html#manual",
        "foo": "foo.html#foo",
        "bar": "foo.html#bar",
    }


<<<<<<< HEAD
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
=======
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
def test_config_malformed_node_fails(tmp_path: Path) -> None:
    with pytest.raises(RuntimeError) as excinfo:
        _render_with_config(
            tmp_path,
            {"items": [{"label": "Bad", "file": "x.md", "children": []}]},
            {},
        )
    assert "exactly one of" in str(excinfo.value.__cause__)

    with pytest.raises(RuntimeError) as excinfo:
        _render_with_config(
            tmp_path,
            {"items": [{"id": "x", "file": 123}]},
            {},
        )
    assert "'file' must be a string" in str(excinfo.value.__cause__)

    with pytest.raises(RuntimeError) as excinfo:
        _render_with_config(
            tmp_path,
            {"items": [{"id": "g", "children": [{"id": "x", "file": "x.md"}]}]},
            {"x.md": "# X {#x}\n\nB.\n"},
        )
    assert "a group requires a non-empty 'label'" in str(excinfo.value.__cause__)


_NIXDOC_SNIPPET1 = (
    "# lib.asserts: assertion functions {#sec-lib-asserts}\n\n"
    "## `lib.asserts.assertMsg` {#function-library-assertMsg}\n\n"
    "Body.\n\n"
    "### Inputs\n\n"
    "`pred`\n\n"
    ": Predicate that needs to succeed\n"
)
_NIXDOC_SNIPPET2 = (
    "# lib.attrsets: attribute set functions {#sec-lib-attrsets}\n\n"
    "## `lib.attrsets.attrByPath` {#function-library-attrByPath}\n\n"
    "Body.\n\n"
    "### Inputs\n\n"
    "`attrPath`\n\n"
    ": A list of strings\n"
)


def _heading_ids(html: str) -> list[str]:
    return re.findall(r'<h[1-6] id="([^"]+)"', html)


def test_config_id_prefix(tmp_path: Path) -> None:
    html = _render_with_config(
        tmp_path,
        {
            "items": [
                {
                    "id": "library",
                    "label": "Library",
                    "id-prefix": "auto-generated",
                    "children": [{"id": "asserts", "file": "functions/library/asserts.md"}],
                }
            ]
        },
        {"functions/library/asserts.md": _NIXDOC_SNIPPET1},
    )
    assert 'id="auto-generated-functions-library-asserts-1.1.1"' in html
    assert "Predicate that needs to succeed" in html


def test_config_id_prefix_keeps_explicit_ids(tmp_path: Path) -> None:
    html = _render_with_config(
        tmp_path,
        {
            "items": [
                {
                    "id": "library",
                    "label": "Library",
                    "id-prefix": "auto-generated",
                    "children": [{"id": "asserts", "file": "asserts.md"}],
                }
            ]
        },
        {"asserts.md": _NIXDOC_SNIPPET1},
    )
    assert 'id="sec-lib-asserts"' in html
    assert 'id="function-library-assertMsg"' in html
    assert 'id="auto-generated-asserts-1"' not in html
    assert 'id="auto-generated-asserts-1.1"' not in html


def test_config_id_prefix_is_unique(tmp_path: Path) -> None:
    html = _render_with_config(
        tmp_path,
        {
            "items": [
                {
                    "id": "library",
                    "label": "Library",
                    "id-prefix": "auto-generated",
                    "children": [
                        {"id": "asserts", "file": "asserts.md"},
                        {"id": "attrsets", "file": "attrsets.md"},
                    ],
                }
            ]
        },
        # Both snippets have "# Inputs" which would collide
        {"asserts.md": _NIXDOC_SNIPPET1, "attrsets.md": _NIXDOC_SNIPPET2},
    )
    generated = [id for id in _heading_ids(html) if id.startswith("auto-generated-")]
    assert len(generated) == 2
    assert len(set(generated)) == 2


def test_config_id_prefix_inherit(tmp_path: Path) -> None:
    html = _render_with_config(
        tmp_path,
        {
            "items": [
                {
                    "id": "outer",
                    "label": "Outer",
                    "id-prefix": "outer",
                    "children": [
                        {"id": "inner", "label": "Inner",
                         "children": [{"id": "asserts", "file": "asserts.md"}]},
                    ],
                }
            ]
        },
        {"asserts.md": _NIXDOC_SNIPPET1},
    )
    generated = [id for id in _heading_ids(html) if id.startswith("outer-")]
    assert len(generated) == 1


def test_config_id_prefix_nested_override(tmp_path: Path) -> None:
    html = _render_with_config(
        tmp_path,
        {
            "items": [
                {
                    "id": "outer",
                    "label": "Outer",
                    "id-prefix": "outer",
                    "children": [
                        {
                            "id": "inner",
                            "label": "Inner",
                            "id-prefix": "inner",
                            "children": [{"id": "asserts", "file": "asserts.md"}],
                        },
                    ],
                }
            ]
        },
        {"asserts.md": _NIXDOC_SNIPPET1},
    )
    generated = [id for id in _heading_ids(html) if id.startswith(("outer-", "inner-"))]
    assert len(generated) == 1
    assert generated[0].startswith("inner-")


def test_config_id_prefix_fails(tmp_path: Path) -> None:
    with pytest.raises(RuntimeError) as excinfo:
        _render_with_config(
            tmp_path,
            {"items": [{"id": "library", "label": "Library",
                        "children": [{"id": "asserts", "file": "asserts.md"}]}]},
            {"asserts.md": _NIXDOC_SNIPPET1},
        )
    assert "heading does not have an id" in str(excinfo.value.__cause__)


def test_config_id_must_be_url_safe(tmp_path: Path) -> None:
    for bad in (
        {"file": "intro.md"}, # missing id
        {"id": "Intro", "file": "intro.md"}, # No uppercase
        {"id": "a/b", "file": "intro.md"}, # no "/" (or other special characters)
        {"id": "", "file": "intro.md"}, # no empty strings
        {"id": "0a", "file": "intro.md"}, # no leading number
        {"id": "foo-bar-", "file": "intro.md"}, # no trailing -
    ):
        with pytest.raises(RuntimeError) as excinfo:
            _render_with_config(
                tmp_path,
                {"items": [bad]},
                {"intro.md": "# Introduction {#intro}\n\nBody.\n"},
            )
        assert "'id' must be lowercase letters and digits optionally separated by dashes" in str(excinfo.value.__cause__)


_NIXDOC_EXPORT = {
    "schemaVersion": 1,
    "groups": [
        {"id": "asserts", "description": "assertion functions"},
        {"id": "attrsets", "description": "attribute set functions"},
    ],
    "entries": [
        {
            "id": "lib.asserts.assertMsg",
            "attrPath": "lib.asserts.assertMsg",
            "description": "Throw if pred is false.\n\n# Inputs\n\n`pred`\n",
            "groups": ["asserts"],
            "source": {"file": "lib/asserts.nix", "line": 21},
        },
        {
            "id": "lib.attrsets.mapAttrs-prime",
            "attrPath": "lib.attrsets.mapAttrs'",
            "description": "Maps over attrs.",
            "groups": ["attrsets"],
            "source": {"file": "lib/attrsets.nix", "line": 42},
        },
    ],
}


def _render_with_collection(tmp_path: Path, export: object, **kwargs: object) -> str:
    return _render_with_config(
        tmp_path,
        {"items": [{"collection": "lib-functions.json", "type": "nixdoc"}]},
        {"lib-functions.json": json.dumps(export)},
        **kwargs,  # type: ignore[arg-type]
    )


def test_config_collection_renders_one_page_per_group(tmp_path: Path) -> None:
    html = _render_with_collection(tmp_path, _NIXDOC_EXPORT)
    # groups become pages, so their headings sit at the level of a config leaf
    assert '<h2 id="sec-functions-library-asserts" class="title"' in html
    assert '<h2 id="sec-functions-library-attrsets" class="title"' in html
    assert "assertion functions" in html
    # entries nest below their group
    assert '<h3 id="function-library-lib.asserts.assertMsg" class="title"' in html
    assert '<h3 id="function-library-lib.attrsets.mapAttrs-prime" class="title"' in html
    assert "lib.attrsets.mapAttrs&#x27;" in html


def test_config_collection_keeps_group_order(tmp_path: Path) -> None:
    html = _render_with_collection(tmp_path, _NIXDOC_EXPORT)
    ids = [id for id in _heading_ids(html) if id.startswith("sec-functions-library-")]
    assert ids == ["sec-functions-library-asserts", "sec-functions-library-attrsets"]


def test_config_collection_pages_are_sidebar_siblings(tmp_path: Path) -> None:
    html = _render_with_collection(tmp_path, _NIXDOC_EXPORT)
    assert 'href="#sec-functions-library-asserts"' in html
    assert 'href="#sec-functions-library-attrsets"' in html


def test_config_collection_prefixes_generated_ids_per_group(tmp_path: Path) -> None:
    html = _render_with_collection(tmp_path, _NIXDOC_EXPORT)
    # '# Inputs' in the doc comment has no authored anchor, so it gets one
    generated = [id for id in _heading_ids(html) if id.startswith("auto-generated-")]
    assert generated and all(id.startswith("auto-generated-asserts-") for id in generated)


def test_config_collection_links_source_to_revision(tmp_path: Path) -> None:
    html = _render_with_collection(tmp_path, _NIXDOC_EXPORT)
    assert 'href="https://github.com/NixOS/nixpkgs/blob/1.0.0/lib/asserts.nix#L21"' in html


def test_config_collection_renders_before_manual(tmp_path: Path) -> None:
    html = _render_with_collection(tmp_path, _NIXDOC_EXPORT)
    assert html.index("assertion functions") < html.index("Manual body.")


def test_config_collection_rejects_unknown_type(tmp_path: Path) -> None:
    with pytest.raises(RuntimeError) as excinfo:
        _render_with_config(
            tmp_path,
            {"items": [{"collection": "lib-functions.json", "type": "options"}]},
            {"lib-functions.json": json.dumps(_NIXDOC_EXPORT)},
        )
    assert "'type' must be one of ['nixdoc']" in str(excinfo.value.__cause__)


def test_config_collection_rejects_label_and_id_prefix(tmp_path: Path) -> None:
    for extra in ({"label": "Library"}, {"id-prefix": "auto-generated"}):
        with pytest.raises(RuntimeError) as excinfo:
            _render_with_config(
                tmp_path,
                {"items": [{"collection": "lib-functions.json", "type": "nixdoc"} | extra]},
                {"lib-functions.json": json.dumps(_NIXDOC_EXPORT)},
            )
        assert "neither 'label' nor 'id-prefix'" in str(excinfo.value.__cause__)


def test_config_collection_excludes_file_and_children(tmp_path: Path) -> None:
    with pytest.raises(RuntimeError) as excinfo:
        _render_with_config(
            tmp_path,
            {"items": [{"collection": "lib-functions.json", "type": "nixdoc", "file": "x.md"}]},
            {"x.md": "# X {#x}\n\nB.\n"},
        )
    assert "exactly one of 'file', 'children' or 'collection'" in str(excinfo.value.__cause__)


def test_config_collection_rejects_unsupported_export(tmp_path: Path) -> None:
    with pytest.raises(RuntimeError) as excinfo:
        _render_with_collection(tmp_path, _NIXDOC_EXPORT | {"schemaVersion": 2})
    assert "nixdoc collection" in str(excinfo.value.__cause__)

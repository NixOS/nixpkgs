# Oleafly packaged by Nixpkgs

`NOTICE` and `THIRD_PARTY_LICENSES.md` in the package's `share/doc/oleafly/`
are retained verbatim from Oleafly. The upstream bundled-binary table describes
vendor releases, not this Nix package:

- Tectonic, Biber, Typst and Pandoc are separate programs built by Nixpkgs;
  TexLab and Tinymist (@tinymistVersion@) also come from Nixpkgs. No upstream
  Pandoc binary or Tinymist archive from Oleafly's build scripts is installed.
- Pandoc @pandocVersion@ runs as a separate process and is licensed under
  GPL-2.0-or-later. See `pandoc-COPYING.md` and the Hackage sources used by
  Nixpkgs: [pandoc-cli](https://hackage.haskell.org/package/pandoc-cli-@pandocVersion@)
  and [pandoc](https://hackage.haskell.org/package/pandoc-@pandocVersion@).
- The upstream llama.cpp mark is replaced with a generic Lucide server icon
  (ISC). The llama.cpp integration itself is unchanged.

Additional notices in `share/doc/oleafly/third-party/` cover the packaged
WebAssembly modules (`SOURCES.md`), CSL styles (authors and license in the
individual `.csl` files), the modified unimathsymbols catalog, and the five
bundled Hunspell dictionaries. Dictionary versions, source files and license
URLs are in upstream `src-tauri/resources/dictionary-packs.json`. For German,
the original dictionary project is [igerman98](https://www.j3e.de/ispell/igerman98/);
the included license option is GPL-3.0.

Update Oleafly through Nix rather than the vendor's in-app updater.

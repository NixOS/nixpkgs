# Bundled WebAssembly provenance

Oleafly's Rust application and TypeScript frontend are built from source. The
following third-party WebAssembly modules are distributed precompiled through
npm; they are **not** rebuilt from their original sources by this derivation.
This is reflected in `meta.sourceProvenance` (`binaryBytecode`). The npm archives
are pinned by integrity hashes in upstream's `pnpm-lock.yaml` and by the Nix
`pnpmDeps` hash. No additional runtime fetch is used for these bundled modules.

| npm package | Distributed module | Upstream source | License |
| --- | --- | --- | --- |
| `@terrastruct/d2` 0.1.33 | `d2.wasm` | [terrastruct/d2, npm gitHead](https://github.com/terrastruct/d2/tree/581c91096b62d644fb5168313142c836b7e68e74/d2js) | MPL-2.0 |
| `harper.js` 2.10.0 | `harper_wasm_bg.wasm` | [automattic/harper v2.10.0](https://github.com/automattic/harper/tree/e2773c6c8b55f028c24574819d266ca03f45c701) | Apache-2.0 |
| `pdfjs-dist` 6.3.289 | `jbig2.wasm`, `openjpeg.wasm`, `qcms_bg.wasm` | [mozilla/pdf.js v6.3.289](https://github.com/mozilla/pdf.js/tree/1c8020a7d4e43668ac287a3ecf9a8dbea17e4c56) | Apache-2.0 plus the bundled PDFium/JBIG2, OpenJPEG and qcms notices |

The final Vite output is checked for the known hashes of five standalone
modules and the five distinct inline payloads listed below. The archive
integrity hashes were checked against the pinned lockfile. This records
artifact origins, not bit-for-bit reproducibility from the linked source trees.
Harper's npm metadata does not include a `gitHead`; the source link is its matching
release tag. Updating these dependencies requires repeating the provenance and
license review, rather than reusing this inventory unchecked.

SHA-256 of the distributed modules before Vite's filename hashing:

```
7b0d5db9e148d1eba9ab7494a468a79fd92aca93fd3a89cad5876e68097170af  d2.wasm
d20b944d75acf59cd0e75ffff57663628f0aa06294b05cc0bbc719f91f9270d7  harper_wasm_bg.wasm
e6bee67724a7b5436fe8162638e3708cfc8d52b6342db69a49715e30ff27cfdc  jbig2.wasm
004a0e62db930ba9ff2a22212f4554d0bb57a0635a8287caf70f98117cee14ba  openjpeg.wasm
663d86126d5f5fcb1c61490f94353e2a8375660b8c5498ab3ebab5a34b08800e  qcms_bg.wasm
```

The Harper and PDF.js package licenses and PDF.js component/font notices are
installed alongside this file. PDF.js also retains its per-component notices in
its bundled asset directories. D2's npm tarball omits a license file, so its
MPL-2.0 text is fetched separately from the npm-reported source commit and pinned
by hash. Its covered source is available at the source link above.

## Inline modules in JavaScript

| npm package | Module | Source and license |
| --- | --- | --- |
| `hunspell-asm` 4.0.2 | Browser spellchecker | MIT [Hunspell-asm](https://github.com/kwonoj/hunspell-asm/tree/b8e719f61e8f5fde76b31e48f42d241383d9790e); its [pinned build recipe](https://github.com/kwonoj/docker-hunspell-wasm/tree/fc6a952fd11ae95f4bce4118c1b41f5bee3d91d1) selects [Hunspell v1.6.2](https://github.com/hunspell/hunspell/tree/v1.6.2), with the licenses in `hunspell-NOTICE` and the accompanying `COPYING` files. |
| `pica` 7.1.1 | Resize convolution, unsharp mask | MIT; [source revision](https://github.com/nodeca/pica/tree/4228a45898036ab7cf0232d1ee4a70e0c3579d28/lib), see `mm_resize/convolve.c` and `mm_unsharp_mask/unsharp_mask.c`. |
| `@excalidraw/excalidraw` 0.18.1 | `hb-subset.wasm` | Matches [Excalidraw's input](https://github.com/excalidraw/excalidraw/tree/v0.18.1/scripts/wasm) and `harfbuzzjs` 0.3.6. [harfbuzzjs](https://github.com/harfbuzz/harfbuzzjs/tree/54e9968f3e641534eb4a2480b2c118696974a522) has MIT/Apache-2.0 notices and pins [HarfBuzz](https://github.com/harfbuzz/harfbuzz/tree/e079dd20304bacd8d753eee2ceacbaa1a3978a34), whose copying terms are included. |
| `@excalidraw/excalidraw` 0.18.1 | `woff2.wasm` | Matches Excalidraw's input and `fonteditor-core` 2.4.0. Its [build script](https://github.com/kekee000/fonteditor-core/tree/cff7621adf444a0899ba413dd9339bbcddfda4fc/woff2src) compiles the MIT wrapper with [WOFF2](https://github.com/google/woff2) and [Brotli](https://github.com/google/brotli), whose MIT notices are included. The script does not pin those two source revisions; their exact revisions are not verified here. |

SHA-256 after decoding the inline modules:

```
51fd40ef5b4f451541a002b62650c33db08dce496109713b49447df10f08290a  hunspell-asm/browser
d3ed41cd8d8530fff15cccbd4bb2d1759d8001985f4480db473687bf8eca961d  pica/convolve
c523bb5dec3c3ae4118d4312d156db0e3f55192e367e82bbcdbd729af5c3e940  pica/unsharp_mask
afda7e08349046612a019713c8f3baae52ee9d064c712919af020cd2634dddd6  excalidraw/woff2
c54655a2f222cfa654bd090207777c90b7ef0df3d87dd32fe0d15d144dbc72a2  excalidraw/hb-subset
```

PDF.js's `quickjs-eval.wasm` and Harper's slim binary are not shipped by this
frontend build. This inventory concerns the bundled WASM components; it is not
an exhaustive inventory of all Rust/JavaScript/font dependencies.

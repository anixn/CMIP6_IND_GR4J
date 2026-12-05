# Archive

Superseded material, retained for audit and never read by the current pipeline.
Toolkit 3.1 R1 puts this at `07_archive/`; the project kept the material inside
the working trees until 4 Dec 2026.

| Folder | Contents | Superseded by | Date |
|---|---|---|---|
| `2026-12-04_withdrawn-four-objective-manuscript/` | `figures/` — `fig00`–`fig10` (PDF + PNG, 24 files); `sources/make_figures.R` — their producer; `sources/flowcharts/` — the Mermaid sources, SVGs, Pele render script and `pele.global.js` | The single-objective manuscript: `figM1`–`figM4` from `04_figures/make_figures_method.R` and `figS1`–`figS5` from `04_figures/make_figures_struct.R` | 2026-12-04 |
| `2026-12-05_figM5_concepts/` | `figM5_concepts.pdf` and `.png`; `make_figures_scheme.R` and `make_schematics_svg.R` | The component matrix (Figure 1) carries the same bookkeeping; the label was never referenced | 2026-12-05 |

Rules for this folder:

- Nothing here may be sourced, included or `\includegraphics`-ed by the
  pipeline. Check before you copy a file back out.
- Files are moved here, not deleted, so that earlier `RUN_SUMMARY.md` entries
  that cite a figure still resolve. Delete a subfolder only when no record
  points at it any more.
- The register in `FIGURES.md` describes the withdrawn set as history and names
  this folder; the current set is registered there too.

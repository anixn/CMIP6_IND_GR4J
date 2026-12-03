# flowcharts/ -- Pele (pele.run) sources for the conceptual figures

The three conceptual flowcharts are Mermaid sources rendered by
[Pele](https://pele.run), the Obsidian Mermaid-to-SVG renderer.

| Figure | Source |
|---|---|
| fig00 graphical abstract | `fig00_graphical_abstract.mmd` |
| fig01 framework | `fig01_framework.mmd` |
| fig02 data flow | `fig02_left_substrate.mmd` + `fig02_right_roster.mmd` (composed side by side) |

## Render

```powershell
Rscript manuscript/figures/flowcharts/render_pele.R
```

The script drives Edge/Chrome through `chromote`, renders each source with
`config: {flowchart: {curve: "step"}}`, captures the SVG, and prints a 160 mm
PDF with Chrome plus a 300-dpi PNG. Chrome is required: librsvg does not resolve
Pele's CSS-variable strokes and would drop the connectors.

Set `CHROMOTE_CHROME` if Edge/Chrome is not at the default path.

## Style

- **Rounded corners:** every node uses Mermaid's rounded-rectangle syntax
  `("...")`; the page sets `--pele-radius: 8px`.
- **Connectors:** `curve: step`, set both in each `.mmd` init directive and in
  the render options.
- **Palette:** Academic Slate fills via `classDef`; text `#1F2D3A`, borders
  `#34495E`, connectors `#718096`.
- **Font:** Roboto from `../fonts/`.

`pele.global.js` is the vendored browser bundle from jsDelivr (`pele@1`, MIT),
so rendering does not need a network connection.

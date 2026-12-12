# MoonWatt design

Start in the [board library](http://127.0.0.1:5186/) and choose a board,
import a local file or open a saved investigation. Once the source is
chosen, follow one physical land through three separate pages.
The header keeps the board, page switcher, search and local import available.
Only the active page mounts. The footer opens the file name, digest and
source line for the current selection.

| Page | Question | Primary controls |
| --- | --- | --- |
| [3D Board](http://127.0.0.1:5186/?view=board) | Where is this part? | Orbit, fit, focus, top, bottom, core visibility, header pins |
| [Copper](http://127.0.0.1:5186/?view=copper) | Where does the saved copper go? | Layer filters, zoom, destination, contact records, SVG export |
| [Circuit](http://127.0.0.1:5186/?view=circuit) | What does the model predict? | Pin list, endpoint diagram, drive and branch controls, trial and case export |

## Selection and navigation

The ELF example starts at carrier header P26 pin 8. The public
excerpt supports UART TX and RX. A catalog pin without matching evidence
has a visible missing-source state. Open the matching KiCad design to
resolve more lands. Other designs show their footprint origins in the
3D view. A part marker identifies a component when a unique pad position
is unavailable.

MoonBit keeps the source, probe, destination, layer and editable draft
in one session. Back and Forward change pages within it. History includes the view
and a generic source family. Reloading a local file route returns to
the library with a prompt to select the file again.
Local source bytes stay in the inspection worker. Changing sources clears
source-specific offsets and drafts. Importing a recognized ELF variant
can reselect the same reference and pin after resolving it again.

One temporary renderer supplies three cached library previews. The live viewport loads on first use. It projects the selection and handles
picking and camera controls. The worker resolves copper from saved geometry.
An expanded path row describes a contact and its source line. The layer
filter applies to the drawing while the list follows the whole path.
In Circuit a line requires an evidenced route from the selected probe to
another land. The DC result is a prediction under editable assumptions.
An undriven device without a model may have an unknown voltage.

## Controls and access

Use blue for primary actions, amber for physical selection and established
layer colors for copper. Keep layer names and pin numbers readable without
color. Search, named controls and the pin list provide keyboard alternatives
to picking. Escape closes a dialog. The narrow layout keeps the page switcher
at the top and moves the inspector below its canvas. Circuit keeps the pin
list below the model on small screens. Drag the divider or focus it and use the arrow keys to adjust the inspector width on desktop.

The [lab](http://127.0.0.1:5186/?lab=1), [PCB inspector](http://127.0.0.1:5186/?inspect=pcb) and [T1 console](http://127.0.0.1:5186/?console=r2)
remain separate tools. The lab also accepts existing workspace fragments.
[Investigations](http://127.0.0.1:5186/?view=investigations) keeps the open
source for photos, comparisons, case reopening and manufacturing review.
The separate advanced inspector requires the original files in its own tab.

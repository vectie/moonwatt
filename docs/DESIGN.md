# MoonWatt design

MoonWatt adopts the existing MoonRobo workspace tokens: cool light background,
white panels, dark ink, blue actions, thin borders, restrained shadows,
rounded panels, system typography, and a consistent outline icon family.
The design deliberately starts inside the usable lab.

Two top-level workspaces keep electronics and robot exploration distinct.
The active task owns the main canvas. Parts stay on the left and guidance
stays on the right. Details, source notes, pin maps, and lengthy specifications
use disclosure. Only the current workspace view is mounted.

On phones, the parts shelf becomes horizontally scrollable, the canvas keeps
its own controls, and the lesson follows below. Tables scroll within their
container. Controls retain keyboard paths, and pins and model parts can be
selected through normal buttons. Focus rings, named icon buttons, native
progress, live feedback, dark theme, reduced motion, and full screen are
supported. Primary text remains independent of canvas graphics.

The UI/UX skill's education search returned a minimal Swiss-style direction.
MoonRobo's existing blue/gray palette and established workspace structure take
precedence over the search's generic teal palette and marketing hero layout.

Renderer inputs are a MoonBit-produced scene projection. Three.js owns
geometry, picking, orbit controls, and illustrative motion. It does not decide
whether a connection is valid or a mission has been completed.

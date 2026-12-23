# Graphics: reaching a Demon's Souls / Dark Souls look

## Can Godot do it?

Yes. Godot 4's Forward+ renderer does more than the PS3-era engines those two games ran on: physically based materials, volumetric fog, real-time global illumination, soft shadows and filmic tonemapping. The engine isn't the gap. Art is.

That look comes from four things, in order of how much each one matters:

1. **Art direction.** Drained colour, deep shade, fog that swallows the distance, and warm fire as the only colour. It's cheap, and the first step is now in the game.
2. **Characters and animation.** Rigged, armoured bodies that move with weight. This is the biggest gap. The heroes and monsters are still built from boxes (`Rig`, `CreatureRig`).
3. **Surfaces.** Stone with real mortar, cracks, damp and wear: photo-based textures with normal, roughness and height maps.
4. **Shapes.** Arches, pillars, bevelled blocks, rubble, banners and bones. Rooms are built from many shaped pieces, not plain slabs.

## Done: the three looks

You choose the look from the title or pause menu.

| Look | What it adds | Cost |
|---|---|---|
| **Plain** | Nothing: the original look. Still the default. | Light |
| **Atmospheric** | Volumetric fog, so torches wear halos and the dark has body. Bounced light off nearby stone (SSIL). Soft shadows from fires and lanterns. A cold ACES grade with drained colour and more contrast. A vignette and film grain. The fog glows purple as Tension climbs. | Moderate on any card from the last 6 to 7 years |
| **Cinematic** | Atmospheric plus SDFGI (real-time global illumination) indoors, so torchlight spills across a whole room. | Heavy |

Split screen draws the world once per pane, so four players on Cinematic costs about four times as much.

Nobody has looked at these on screen yet. The tests only prove they switch on cleanly. The fog thickness, exposure and grade are a first guess, and the numbers to tune are all at the top of `scripts/core/graphics.gd`.

## Next, in order of value for effort

1. **Real stone textures.** This is the biggest win for the least work. Swap the noise textures in `materials/*.tres` for CC0 photo-scanned sets from [ambientCG](https://ambientcg.com) or [Poly Haven](https://polyhaven.com) (colour, normal, roughness, ambient occlusion and height). The materials already use world-space triplanar mapping, so every tile picks the new textures up with no tile edits. Add a roughness map with puddles and turn on screen-space reflections, and you get wet floors. That's about 30 to 60 MB of images, so consider Git LFS.
2. **Small touches that sell the look.** Embers rising off fires. Dust motes, and denser fog volumes in low rooms (`FogVolume`). Decals for blood, moss, cracks and soot above torches. Candles and bones in alcoves. All of this can be scripted, with no artist needed.
3. **Shaped tile pieces.** Replace the plain wall slabs with modular meshes: arches over doors, pillars, bevelled blocks and broken edges. This means new tile scenes, which are hand-edited, so it needs your OK. The pieces can come from Blender or from asset kits; check each kit's licence allows use in Godot. Most free kits are low-poly and cartoonish, which is the wrong look.
4. **Real characters.** This is the long pole: weeks, not days.
   - Bodies: MakeHuman / MPFB (its output is CC0) or a licensed base mesh, with armour pieces on top.
   - Animation: [Mixamo](https://www.mixamo.com) (free, with an Adobe account; its licence allows use in games), retargeted onto Godot's humanoid skeleton.
   - The work that matters: tying combat timing to animation. Every directional attack, guard and stagger in `Rig` is a pose built in code today. Each would become an animation clip with the same wind-up and strike timing, so the duel rules don't change.
   - This needs your eye at every step.
5. **Baked light.** Out for now. Lightmaps need the level fixed before baking, and dungeons are stitched together at runtime. SDFGI stands in. The hand-made dungeons (the Barrow, the cellar) could be baked later.

## What isn't realistic

- A small team matching FromSoftware's art volume: hundreds of unique armour sets, monsters and hand-built areas. The renderer can match the look. Matching the amount of content takes artists' time.
- Lightmap-quality light in stitched dungeons. SDFGI gets close, at a performance cost.

The realistic target is the *look* of Demon's Souls: its light, fog, surfaces and colour on a smaller set of models.

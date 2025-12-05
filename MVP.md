# Requirement Document: Goo Tower MVP

## Purpose
Create a minimal playable prototype inspired by World of Goo.  
The MVP should demonstrate core player interaction, simple visuals, and basic physics to validate the tower-building gameplay loop.

## Interaction
- Drag-and-drop: Player picks balls from a pool and places them in the play area.
- Connection on drop: A ball connects to the nearest neighbor within threshold at placement time (single connection rule).
- Free fall: Detached balls automatically fall under gravity until picked up again.

## Visuals
- Goo balls rendered as circles with pseudo-3D shading and highlights.
- Elastic connections drawn as straight lines between connected balls.
- Drop shadows under balls to reinforce depth.
- Minimal UI: pool of available balls and a height counter.

## Physics
- Gravity applied to all balls.
- Spring-based connections between balls (elastic force).
- Basic damping to stabilize oscillations.
- Collision detection with ground and obstacles.

# World of Goo - Implementation Plan

## Overview
Implement a basic working version of World of Goo game in Elm using SVG rendering. The game features draggable goo balls that connect via strands, with physics simulation including gravity, tension, and strand breaking mechanics.

## Critical Files to Modify
1. `src/Main.elm` - Complete game implementation (all code goes here)

## Core Features

### 1. Game Mechanics
1. Goo balls with position, velocity, and physics
2. Strands connecting balls with spring-like physics
3. Strands break when tension exceeds threshold
4. Each ball has max strand limit (configurable, default 4)
5. Drag balls to reposition them
6. Click/drop on valid targets to create new strands
7. Win condition: get ball(s) to goal pipe

### 2. Interaction System
1. **Drag Highlighting** - When dragging a ball, show:
   - Green circle highlights around connectable balls
   - Dashed preview lines to potential connections
   - Only show balls that:
     - Are within connection range (~150px)
     - Aren't already connected to dragged ball
     - Haven't reached their max strand limit
     - Dragged ball hasn't reached its limit
2. Real-time update of connectable balls as position changes during drag
3. Create strand when dropping on a valid target

### 3. Physics System
1. Gravity pulls balls downward
2. Strands act as springs (Hooke's Law)
3. Verlet integration for position updates
4. Strand tension calculated from extension
5. Strands break when tension > threshold
6. Update ball strand counts when creating/breaking strands

### 4. Visual Feedback for Strain
1. **Color change**: green → yellow → red based on tension
2. **Thickness change**: Strands get thicker under tension
3. **Wobble animation**: Visual shake when near breaking (CSS/SVG animation)
4. **Particle effects**: Small visual burst when strand breaks (future enhancement)

## Implementation Steps

### Step 1: Type Definitions (10-15 min)
1. Define type aliases: `BallId`, `Position`, `Vector`, `Pixels`, `Seconds`
2. Define `Ball` type with: id, position, velocity, mass, radius, maxStrands, currentStrandCount, isAnchored
3. Define `Strand` type with: ball1, ball2, restLength, stiffness, breakThreshold, currentTension
4. Define `DragState` type: NotDragging | Dragging { ballId, offset, connectableBalls }
5. Define `GamePhase` type: Playing | Won | Lost
6. Define `Goal` type with position, radius, requiredBalls
7. Define complete `Model` with: balls (Dict), strands (List), dragState, goal, gamePhase, svgViewBox, gravity
8. Define `Msg` type: Tick, MouseDown, MouseMove, MouseUp, NoOp

### Step 2: Helper Functions (15-20 min)
1. Vector math: `addVector`, `subtractVector`, `scaleVector`, `vectorMagnitude`, `normalizeVector`
2. `distanceBetween : Position -> Position -> Float`
3. `toSvgCoordinates : ViewBox -> Position -> Position` (initially 1:1 mapping)
4. `findBallAtPosition : Position -> Dict BallId Ball -> Maybe BallId`
5. `isStrandConnectedTo : BallId -> Strand -> Bool`
6. `isBallInGoal : Goal -> Ball -> Bool`

### Step 3: Physics System (25-30 min)
1. `calculateStrandForce : Ball -> Ball -> Strand -> Vector`
   - Compute extension from rest length
   - Apply Hooke's Law: F = -k × extension
   - Return force vector toward other ball
2. `calculateForces : Dict BallId Ball -> List Strand -> BallId -> Vector`
   - Sum gravity force and all strand forces
   - Return zero for anchored balls
3. `updateStrandTension : Dict BallId Ball -> Strand -> Strand`
   - Calculate current length
   - Compute tension from extension
   - Update strand's currentTension field
4. `updateStrands : Dict BallId Ball -> List Strand -> List Strand`
   - Update all strand tensions
   - Filter out strands with tension > breakThreshold
5. `handleBrokenStrands : List Strand -> List Strand -> Dict BallId Ball -> Dict BallId Ball`
   - Find broken strands (in old but not new)
   - Decrement currentStrandCount for both balls in each broken strand
6. `updateBallPhysics : Seconds -> Dict BallId Ball -> List Strand -> Dict BallId Ball`
   - For each non-anchored ball:
     - Calculate net force
     - Update velocity: v' = v + (F/m) × dt
     - Apply damping: v' = v' × 0.99
     - Update position: p' = p + v × dt

### Step 4: Interaction System (20-25 min)
1. `findConnectableBalls : BallId -> Dict BallId Ball -> List Strand -> Set BallId`
   - Check dragged ball hasn't reached max strands
   - Filter balls within max distance (~150px)
   - Exclude already connected balls
   - Exclude balls at max strand capacity
   - Return Set of valid ball IDs
2. `startDragging : BallId -> Position -> Model -> DragState`
   - Calculate offset from ball center to mouse
   - Compute connectable balls
   - Return Dragging state
3. `updateDraggedBall : Position -> DragInfo -> Dict BallId Ball -> Dict BallId Ball`
   - Update ball position to mouse + offset
   - Reset velocity to zero
4. `createStrandBetween : BallId -> BallId -> Model -> Model`
   - Create new strand with rest length = current distance
   - Increment currentStrandCount for both balls
   - Add strand to model
5. `handleDrop : Position -> DragInfo -> Model -> Model`
   - Find ball at drop position
   - Check if it's in connectableBalls set
   - If yes, create strand; otherwise just release

### Step 5: Rendering (30-35 min)
1. Main SVG structure with viewBox and mouse handlers
2. `renderStrand : Dict BallId Ball -> Strand -> Svg Msg`
   - Get both ball positions
   - Calculate color based on tension (use thresholds: 0.5, 0.8 of breakThreshold)
   - Calculate stroke width based on tension (2-5px range)
   - Render SVG line with dynamic styling
3. `renderBall : DragState -> Ball -> Svg Msg`
   - Render circle at position
   - Highlight if being dragged (different fill color)
   - Red stroke if at max strand capacity
   - Add mouseDown handler
4. `renderHighlights : DragState -> Dict BallId Ball -> Svg Msg`
   - For dragging state only:
     - Render green circles around connectable balls (radius + 5px)
     - Render dashed preview lines from dragged ball to connectable balls
     - Use opacity 0.5-0.7 for highlights
5. `renderGoal : Goal -> Svg Msg`
   - Golden circle with opacity 0.3
6. Add wobble animation (CSS or SVG animate for strands near breaking)

### Step 6: Update Logic (20-25 min)
1. Handle `Tick`:
   - Update strand tensions
   - Handle broken strands (update counts)
   - Update ball physics
   - Check win condition (balls in goal)
   - Update game phase
2. Handle `MouseDown ballId pos`:
   - Convert to SVG coordinates
   - Start dragging
3. Handle `MouseMove pos`:
   - If dragging:
     - Update ball position
     - Recalculate connectable balls (position changed)
4. Handle `MouseUp pos`:
   - If dragging:
     - Handle drop (create strand if valid)
     - Clear drag state

### Step 7: Initial State (15-20 min)
1. Create ground-based anchor balls (2-3 fixed balls at bottom)
2. Create free balls on or near ground (3-5 balls)
3. Position goal pipe above ground (requires building upward)
4. Set configurable constants at top of file:
   ```elm
   -- Game Configuration
   maxStrandsPerBall = 4
   maxConnectionDistance = 150.0
   strandStiffness = 0.5
   strandBreakThreshold = 100.0
   gravity = { x = 0, y = 200 }
   ballRadius = 15.0
   svgWidth = 800
   svgHeight = 600
   ```

### Step 8: Subscriptions (5 min)
1. Subscribe to animation frame when Playing
2. Stop physics when Won or Lost

### Step 9: Testing & Tuning (15-20 min)
1. Verify compilation: `elm make src/Main.elm --output=NUL`
2. Test drag highlighting works
3. Test strand creation
4. Test strand breaking under strain
5. Test max strand limit enforcement
6. Tune physics parameters (gravity, stiffness, break threshold)
7. Adjust visual feedback (colors, thresholds)

## Key Design Decisions

1. **Single Source of Truth**: Ball positions stored once in Dict, strands reference by ID
2. **Impossible States**: Use types to prevent invalid states (DragState, GamePhase)
3. **Configurable Constants**: Top-level constants for easy tuning, can move to model later
4. **Strand Count Tracking**: Maintain currentStrandCount on balls, update carefully when creating/breaking
5. **Real-time Highlights**: Recalculate connectable balls during drag for accurate feedback
6. **Physics Simplicity**: Use simple Verlet integration, no rotation/complex collision (good enough)
7. **Visual Feedback**: Multi-layered (color + thickness + animation) for clear strain indication

## Tunable Parameters (Start With)
1. `maxStrandsPerBall = 4`
2. `maxConnectionDistance = 150.0` (pixels)
3. `strandStiffness = 0.5`
4. `strandBreakThreshold = 100.0`
5. `gravity = { x = 0, y = 200 }` (pixels/s²)
6. `dampingFactor = 0.99`
7. `timeStep = 1/60` (seconds)
8. Color thresholds: 50% (green→yellow), 80% (yellow→red)

## Future Enhancements (Not in Initial Version)
1. Particle effects on strand break
2. Sound effects
3. Multiple ball types
4. Ball spawning mechanics
5. Multiple levels
6. Better collision detection
7. Undo functionality
8. Level editor

## Estimated Total Time
Approximately 2.5-3 hours for complete working version with all core features.

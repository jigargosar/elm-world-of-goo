# World of Goo - Next Steps: Building Towers

## Current State
- ✅ Two balls with spring physics working
- ✅ Max length constraint (150px) - smooth following when dragged
- ✅ Spring forces (pull together when stretched, push apart when compressed)
- ✅ Position-based constraint solver
- ✅ Gravity and ground collision working

## Goal
Enable building towers by connecting balls with strands

---

## Step 1: Add More Balls + Hardcoded Strands
**Goal:** Test multi-ball physics and tower stability

**Add:**
- 4-6 balls total
- 1-2 anchored balls (fixed base, can't move)
- Hardcoded strands forming simple tower/triangle structure

**Test:**
- Structure holds shape under gravity
- Dragging one ball moves connected structure smoothly
- No jittering, explosions, or instability
- Multiple strands per ball work correctly
- Ground collision with multiple balls

**Why:** Validate physics engine before adding interaction

---

## Step 2: Drag-to-Connect Strands
**Goal:** Create strands by dragging balls near each other

**Interaction:**
1. Drag ball A
2. If ball B within connection radius (~150px):
   - Highlight ball B (green glow/outline)
   - Show potential connection
3. Release mouse:
   - If over highlighted ball → create strand A-B
   - Otherwise → just release

**Add:**
- `maxConnectionDistance` constant
- `maxStrandsPerBall` constant (e.g., 4)
- Find connectable balls during drag
- Render highlights on connectable balls
- On mouse up: create strand if valid
- Check limits: max strands, already connected, etc.

**Why:** Core building mechanic - player creates structure

---

## Step 3: Visual Strand Tension
**Goal:** Show which strands are stressed

**Implement:**
- Calculate tension: `(currentLength - restLength) / (maxLength - restLength)`
- Color strands by tension:
  - Green: 0-50% (safe)
  - Yellow: 50-80% (stressed)
  - Red: 80-100% (danger)

**Why:** Player feedback - see which connections might break

---

## Step 4: Strand Breaking
**Goal:** Strands break when stretched beyond max

**Implement:**
- When `distance > maxLength`: remove strand from model
- Remove from both physics and rendering
- Optional: visual/sound feedback on break

**Why:** Prevents infinite stretching, adds challenge

---

## Implementation Order
1. ✅ **Step 1** - Validate physics with complex structures
2. **Step 2** - Add building interaction
3. **Step 3** - Add visual feedback
4. **Step 4** - Add breaking mechanic

---

## Not Doing (Yet)
- Min length constraint - unnecessary, springs naturally push apart
- Ball spawning
- Goal/win condition
- Different ball types
- Undo

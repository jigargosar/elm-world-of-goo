# World of Goo - Next Steps

## Current State
- ✅ Two balls with spring physics working
- ✅ Max length constraint (150px) with smooth dragging
- ✅ Elastic behavior within limits
- ✅ Clean position-based constraint solver

## Next Steps

### 1. Add Min Length Constraint
**Goal:** Prevent balls from compressing too close together

**Approach:**
- Add `strandMinLength` constant (e.g., 50px)
- In constraint solver, if `distance < minLength`:
  - Push balls apart to exactly minLength
  - Similar to max length but opposite direction

**Why:** Prevents balls overlapping, maintains structure integrity

---

### 2. Add More Balls (3-4 total)
**Goal:** Test multi-ball physics and connected structures

**Setup:**
- Add 1-2 more balls
- Create triangle or chain configuration
- Test stability with multiple strands per ball

**Why:** Validate physics works with complex structures

---

### 3. Test Multi-Ball Stability
**Goal:** Ensure physics doesn't explode with multiple constraints

**Check:**
- Balls maintain relative positions
- No jittering or oscillations
- Dragging one ball affects connected structure smoothly
- Ground collision works with multiple balls

**Why:** Find edge cases before adding more features

---

### 4. Add Strand Breaking
**Goal:** Strands break when stretched beyond max

**Approach:**
- Currently max length just constrains position
- Add breaking: if `distance > strandMaxLength` for N frames:
  - Remove strand from model
  - Visual feedback (snap animation?)

**Why:** Core World of Goo mechanic

---

### 5. Visual: Color Strands by Tension
**Goal:** Show strand stress visually

**Approach:**
- Calculate tension: `(currentLength - restLength) / (maxLength - restLength)`
- Color scale:
  - Green: 0-50% tension
  - Yellow: 50-80% tension
  - Red: 80-100% tension

**Why:** Player feedback, easier to understand physics

---

## Later (Not Immediate)
- Strand creation via drag-drop
- Goal pipe and win condition
- More ball types
- Sound effects
- Particle effects on break

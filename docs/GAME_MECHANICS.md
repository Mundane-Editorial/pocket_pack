# Authoritative rules · proposed V1

- Select one instance. Rotate clockwise through permitted orientations. For screen coordinates transform each local (x,y) into (−y,x), then subtract the minimum x and y. Anchor the normalized bounding box at its top left, even if that corner is empty.
- Map each offset to (row+y,column+x). Ignore only this instance’s previous occupancy. Every cell must be in bounds, unblocked, vacant, inside any assigned zone and within one compartment where required. Upright items allow only 0°. Preview and commit use the same validator.
- Drag with a visible preview or select then tap an anchor. Reject additional pointers. Cancel, invalid drop or unchanged placement restores the previous state without history, cost or move count. Rotation in the tray is a preview. A legal board rotation or relocation counts as one committed move.
- Keep reversible before/after snapshots. Unlimited free undo restores the last placement. Proposed scoring counts cumulative committed moves even after undo. Confirmed restart resets the attempt and history. Previously spent coins stay spent.
- A hint proposes a legal next move with a verified continuation. If stuck, suggest a verified undo or reposition. Timeout means unknown. Never charge for unknown or unavailable guidance.
- Win once when every required instance is placed and all rules pass globally. Empty cells are allowed. Freeze input during completion. Award one star for completion, two within the hint allowance, three with zero hints and moves at or below target. Keep the best result. No time penalty.

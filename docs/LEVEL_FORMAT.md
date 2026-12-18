# Level JSON v1

Proposed fixture for the paper test. Sprite names are placeholders. Coordinates are zero based. Board pairs use row then column. Shape pairs use x then y.

```json
{
  "schemaVersion": 1, "id": "paper_01", "chapter": "travel",
  "title": "Small bag", "difficulty": "easy",
  "board": {"rows": 4, "columns": 4, "blockedCells": [[0,3],[1,1],[1,3],[2,3],[3,3]]},
  "objects": [
    {"id":"L","sprite":"boot.png","category":"footwear","shape":[[0,0],[0,1],[0,2],[1,2]],"allowedRotations":[0,90,180,270]},
    {"id":"S","sprite":"scarf.png","category":"clothing","shape":[[0,0],[1,0],[2,0]],"allowedRotations":[0,90]},
    {"id":"B","sprite":"bottle.png","category":"liquid","shape":[[0,0],[0,1]],"allowedRotations":[0]}
  ],
  "rules": [], "moveTarget": 3, "hintAllowance": 1, "rewards": {"coins": 30}
}
```

Require all fields shown. IDs are nonempty strings unique within their collection. Require positive integer dimensions and move target, nonnegative integer allowance and reward, unique in-range blocked cells, nonempty normalized four-connected integer masks without duplicates and nonempty permitted quarter turns including zero. Reject missing assets in production. V1 fixture supports an empty rules array. Specify zone and compartment records before introducing those levels. Reject unknown rules and versions.

Verify a solution before shipping. Generate from a known valid arrangement, shuffle, then verify independently with bounded backtracking and symmetry elimination. Use a verified bundled fallback on timeout. Preserve the generator version and original puzzle when resuming.

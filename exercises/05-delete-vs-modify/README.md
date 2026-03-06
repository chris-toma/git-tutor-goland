# Exercise 05: Delete vs Modify (Edit/Delete Conflict)

## Concept

This exercise introduces an **edit/delete conflict** -- one of the trickiest types of merge conflict. One branch **deletes** a function and replaces it with something entirely new, while the other branch **modifies and enhances** the same function. Git does not know whether to keep the deletion or the modification.

This happens in real projects when one developer decides to replace a component (e.g., switch from file storage to database storage) while another developer improves the existing component (e.g., adds JSON and CSV support to file storage). Neither developer is wrong -- they just made different architectural decisions.

## Setup

```bash
cd exercises/05-delete-vs-modify
./setup.sh
```

Open `workspace/exercise-05` in GoLand.

## What Happened

1. **Initial commit**: `task/store.go` with `SaveToFile()` that writes tasks in pipe-delimited text format, and `LoadFromFile()` that reads them back
2. **Branch `feature/database-storage`**: Deletes `SaveToFile()` entirely, adds `SaveToDatabase()`, `LoadFromDatabase()`, and `InitDatabase()` using `database/sql`
3. **Branch `feature/multi-format-export`**: Enhances `SaveToFile()` to accept a format parameter and support text, JSON, and CSV output. Adds `FileFormat` type, `saveText()`, `saveJSON()`, `saveCSV()` helper functions
4. **Merge attempt**: While on `feature/database-storage`, attempted to merge `feature/multi-format-export`

## What the Conflict Looks Like

This conflict is particularly complex because the two branches have fundamentally different approaches to the same area of code:

- The import blocks conflict (different packages needed)
- The `SaveToFile` function was deleted on one side and heavily modified on the other
- New types, constants, and functions were added by the multi-format branch
- The `LoadFromFile` function may also have minor conflicts

GoLand may present this as a large conflict covering most of the file.

## Shortcuts and UI Elements Used in This Exercise

| Action | Menu Path | Keyboard Shortcut |
|--------|-----------|-------------------|
| Resolve conflicts | **Git > Resolve Conflicts...** | — |
| Open Terminal | **View > Tool Windows > Terminal** | **Alt+F12** (Win/Linux) / **Option+F12** (macOS) |
| Commit changes | **Git > Commit...** | **Ctrl+K** (Win/Linux) / **Cmd+K** (macOS) |
| Apply non-conflicting changes | Magic wand icon in merge tool toolbar | — |
| Jump to next difference | — | **F7** |
| Jump to previous difference | — | **Shift+F7** |
| Optimize imports | **Code > Optimize Imports** | **Ctrl+Alt+O** (Win/Linux) / **Cmd+Option+O** (macOS) |
| Undo in center panel | — | **Ctrl+Z** (Win/Linux) / **Cmd+Z** (macOS) |

## Resolution Flow

```
  GoLand → Git > Resolve Conflicts...
       │
       ▼
  double-click task/store.go
       │
       ▼
  Click ✨ (Apply Non-Conflicting Changes)
       │
       ▼
  ┌─ Decision point: ──────────────────────────┐
  │  Keep file export (>>)?                    │
  │  Keep database (<<)?                       │
  │  Keep BOTH (edit center panel)?            │
  └────────────────────────────────────────────┘
       │
       ▼
  Resolve main.go too if conflicted (same dialog)
       │
       ▼
  Click [Apply] → Ctrl+K/Cmd+K → [Commit] → Done ✓
```

## Step-by-Step: Resolving in GoLand

### Step 1: Open the Merge Tool

Go to the top menu bar and click **Git > Resolve Conflicts...**

A dialog titled **"Conflicts"** appears. You will see one file listed:

- `task/store.go` -- labeled **"Modified in both"**

Double-click `task/store.go`, or select it and click **Merge...**

GoLand opens the three-way merge tool with three panels.

### Step 2: Assess the Situation

Before clicking any buttons, take time to scroll through both panels and understand what each branch did. This is an edit/delete conflict, so the two sides are fundamentally different.

**Left panel ("Yours" -- `feature/database-storage`)**:
- No `SaveToFile` function -- it was deleted
- Has `SaveToDatabase`, `LoadFromDatabase`, `InitDatabase` functions
- Uses `"database/sql"` import
- The entire storage approach was replaced with database storage

**Right panel ("Theirs" -- `feature/multi-format-export`)**:
- Enhanced `SaveToFile` function with a format parameter
- Has `FileFormat` type and format constants
- Has `saveText`, `saveJSON`, `saveCSV` helper functions
- Uses `"encoding/csv"`, `"encoding/json"`, `"strconv"` imports
- The original file-based approach was expanded with multiple formats

You will see large red-highlighted blocks in both panels. This is because the two branches took completely different directions with the same code.

### Step 3: Decide Your Architecture

You have three valid approaches:

**Option A -- Keep database storage only:** Click the **`>>`** arrow for every red-highlighted conflict region to accept the left side throughout. The file-based approach is replaced entirely.

**Option B -- Keep multi-format file storage only:** Click the **`<<`** arrow for every red-highlighted conflict region to accept the right side throughout. The database approach is discarded.

**Option C -- Keep both** (recommended for this exercise): Include the database functions AND the multi-format file functions. The application supports both storage backends. This requires a mix of accepting sides and manual editing.

### Step 4: Apply Non-Conflicting Changes

Click the **"Apply Non-Conflicting Changes"** button (magic wand icon) in the merge tool toolbar. This resolves any green-highlighted regions automatically. Check the status bar at the bottom for remaining conflicts.

### Step 5: Resolution (Option C -- Keep Both)

Work through the conflict regions using **F7** to jump between them:

**Import block:** You need all imports from both sides. Click **`>>`** to accept the left side's imports, then click in the center panel and manually add the missing imports from the right side (`"encoding/csv"`, `"encoding/json"`, `"strconv"`). The combined import block should include:

```go
import (
    "database/sql"
    "encoding/csv"
    "encoding/json"
    "fmt"
    "os"
    "strconv"
    "strings"
)
```

**Type and constants:** Press **F7** to jump to the next conflict. If the `FileFormat` type and format constants from the right side are in a conflict region, click **`<<`** to accept them from the right panel.

**Functions:** For each remaining conflict region, decide which side provides the content:
- Regions containing `SaveToDatabase`, `LoadFromDatabase`, `InitDatabase` -- click **`>>`** to accept from the left.
- Regions containing `SaveToFile` (enhanced), `saveText`, `saveJSON`, `saveCSV` -- click **`<<`** to accept from the right.
- If a region contains functions from both sides competing for the same space, accept one side and then manually add the other side's functions by typing in the center panel.

### Step 6: Handle the `LoadFromFile` Conflict

Press **F7** to find the `LoadFromFile` conflict. Both branches have a version of this function. The right side's version includes a small enhancement (reading the priority field from a 4-part line). Click the **`<<`** arrow to accept the right side's more capable version.

### Step 7: Final Review

Before saving, scroll through the entire center panel to verify:
- All import statements are present and not duplicated
- All database functions are present: `SaveToDatabase`, `LoadFromDatabase`, `InitDatabase`
- All file functions are present: `SaveToFile`, `saveText`, `saveJSON`, `saveCSV`, `LoadFromFile`
- The `FileFormat` type and its constants are present
- The status bar at the bottom shows **"0 unresolved conflicts"**

### Step 8: Save and Commit

1. Click the **Apply** button in the bottom-right corner of the merge tool. The file is saved and marked as resolved.

2. Optionally, open `task/store.go` in the editor and press **Ctrl+Alt+O** (Win/Linux) or **Cmd+Option+O** (macOS) to run **Optimize Imports** and clean up any duplicate or misordered imports.

3. Commit the merge:

   **Option A -- Commit dialog:** Press **Ctrl+K** (Win/Linux) or **Cmd+K** (macOS). Verify `task/store.go` is under **Changes**. Click **Commit**.

   **Option B -- Terminal:** Press **Alt+F12** (Win/Linux) or **Option+F12** (macOS), then run:
   ```bash
   git add task/store.go
   git commit -m "merge database storage and multi-format file export"
   ```

### If Something Goes Wrong

- **To close the merge tool without saving:** Click **Cancel** (bottom-right, next to Apply) or press **Escape**. The conflict remains unresolved.
- **To undo a change in the merge tool:** Press **Ctrl+Z** (Win/Linux) or **Cmd+Z** (macOS) while your cursor is in the center panel.
- **To abort the merge entirely:** Go to **Git > Abort Merge** from the top menu bar, or run `git merge --abort` in the terminal (**Alt+F12** / **Option+F12**).
- **To start completely over:** Re-run the setup script:
  ```bash
  cd exercises/05-delete-vs-modify
  ./setup.sh
  ```

## Understanding "Yours" vs "Theirs" Here

This is a **merge**:

- **Yours / Left** = `feature/database-storage` (you are on this branch)
- **Theirs / Right** = `feature/multi-format-export` (being merged in)

## Verification

```bash
# No conflict markers
grep -c "<<<<<<" task/store.go   # Should be 0

# Code compiles (note: database/sql is used but without a driver,
# which is fine -- the code is structurally valid)
go build ./...

# Check all expected functions exist
grep "^func " task/store.go
# Should include: SaveToDatabase, LoadFromDatabase, InitDatabase,
#                 SaveToFile, saveText, saveJSON, saveCSV, LoadFromFile

# Verify merge commit
git log --oneline --graph -5
```

## Deep Dive: Edit/Delete Conflicts

### How Git Sees Deletions

When one branch deletes lines and the other modifies them, git has a genuine dilemma:

- **Side A says**: "Remove these lines entirely"
- **Side B says**: "Change these lines to something better"

Git cannot know which intent is correct. Maybe Side A deleted the code because it was obsolete. Or maybe Side A was just refactoring and moved the code elsewhere. Git does not understand intent -- it only sees line-level changes.

### The "Delete + Recreate" Pattern

In this exercise, Branch A did not just delete `SaveToFile` -- it replaced it with `SaveToDatabase`. From git's perspective:

1. The lines containing `SaveToFile` were removed (deletion)
2. New lines containing `SaveToDatabase` were added (addition)

Git treats these as separate operations. The deletion conflicts with Branch B's modification, but the addition of `SaveToDatabase` might not conflict at all (depending on where it was inserted).

### How GoLand Presents Edit/Delete Conflicts

GoLand's merge tool handles edit/delete conflicts by showing:

- **Left panel**: The version without the deleted code (or with replacement code)
- **Right panel**: The version with the modified code
- **Center panel**: Initially empty or showing the base version for the conflicting region

You will see large red/green highlighted blocks in both panels. The key is to read both sides and understand the intent before deciding what goes in the center.

### Prevention Strategies

Edit/delete conflicts are hard to prevent entirely, but these practices help:

1. **Communicate architectural changes early.** If you are going to replace a major component, let your team know so they do not invest time improving the old one.
2. **Use feature flags.** Instead of deleting old code immediately, add the new code alongside it and switch between them via configuration.
3. **Merge frequently.** The longer branches diverge, the more likely this kind of conflict becomes.
4. **Small, focused branches.** A branch that "replaces file storage with database storage" and a branch that "adds CSV export" are clearly different concerns that should be coordinated.

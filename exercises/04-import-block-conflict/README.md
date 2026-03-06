# Exercise 04: Import Block Conflict

## Concept

This exercise focuses on a very common Go-specific conflict: **conflicting import blocks**. When two branches add different imports to the same file, the import blocks collide. Go has strict rules about imports (unused imports cause compilation errors, import order matters for readability), and GoLand has excellent tooling to help manage them.

You will learn to resolve import conflicts and then use GoLand's **Optimize Imports** feature to clean up the result.

## Setup

```bash
cd exercises/04-import-block-conflict
./setup.sh
```

Open `workspace/exercise-04` in GoLand.

## What Happened

1. **Initial commit**: `utils/helpers.go` with `import "fmt"` and two simple helper functions
2. **Branch `feature/json-export`**: Adds `"encoding/json"`, `"os"` to imports and the internal `"taskmanager/task"` import. Adds `ExportJSON()` and `ImportJSON()` functions
3. **Branch `feature/sort-and-filter`**: Adds `"sort"`, `"strings"` to imports and `"taskmanager/task"`. Adds `SortByPriority()`, `SortByTitle()`, `FilterByCategory()`, `FilterByQuery()`, and `FilterPending()` functions
4. **Merge attempt**: While on `feature/json-export`, attempted to merge `feature/sort-and-filter`

## What the Conflict Looks Like

The primary conflict is in the import block:

```go
<<<<<<< HEAD
import (
    "encoding/json"
    "fmt"
    "os"

    "taskmanager/task"
)
=======
import (
    "fmt"
    "sort"
    "strings"

    "taskmanager/task"
)
>>>>>>> feature/sort-and-filter
```

Both sides added different standard library imports and both added the same internal import (`"taskmanager/task"`). The function bodies may also conflict if they were inserted at overlapping positions.

## Shortcuts and UI Elements Used in This Exercise

| Action | Menu Path | Keyboard Shortcut |
|--------|-----------|-------------------|
| Resolve conflicts | **Git > Resolve Conflicts...** | — |
| Open Terminal | **View > Tool Windows > Terminal** | **Alt+F12** (Win/Linux) / **Option+F12** (macOS) |
| Commit changes | **Git > Commit...** | **Ctrl+K** (Win/Linux) / **Cmd+K** (macOS) |
| Apply non-conflicting changes | Magic wand icon in merge tool toolbar | — |
| Optimize imports | **Code > Optimize Imports** | **Ctrl+Alt+O** (Win/Linux) / **Cmd+Option+O** (macOS) |
| Jump to next difference | — | **F7** |
| Jump to previous difference | — | **Shift+F7** |
| Undo in center panel | — | **Ctrl+Z** (Win/Linux) / **Cmd+Z** (macOS) |

## Resolution Flow

```
  GoLand → Git > Resolve Conflicts... → double-click utils/helpers.go
       │
       ▼
  Click ✨ → F7 to jump to first conflict
       │
       ▼
  Import block: >> then << (Accept Both) → edit center to clean up
       │
       ▼
  Function conflicts: >> then << or edit center
       │
       ▼
  Click [Apply] → Ctrl+Alt+O/Cmd+Option+O (Optimize Imports)
       │
       ▼
  Ctrl+K/Cmd+K → [Commit] → Done ✓
```

## Step-by-Step: Resolving in GoLand

### Step 1: Open the Merge Tool

Go to the top menu bar and click **Git > Resolve Conflicts...**

A dialog titled **"Conflicts"** appears. You will see one file listed:

- `utils/helpers.go` -- labeled **"Modified in both"**

Double-click `utils/helpers.go`, or select it and click **Merge...**

GoLand opens the three-way merge tool with three panels:

- **Left panel ("Yours")**: The `feature/json-export` version with `"encoding/json"`, `"os"` imports and `ExportJSON()`/`ImportJSON()` functions.
- **Right panel ("Theirs")**: The `feature/sort-and-filter` version with `"sort"`, `"strings"` imports and `SortByPriority()`/`SortByTitle()`/`FilterByCategory()`/`FilterByQuery()`/`FilterPending()` functions.
- **Center panel ("Result")**: The merged output that will be saved.

### Step 2: Apply Non-Conflicting Changes

Click the **"Apply Non-Conflicting Changes"** button (magic wand icon) in the merge tool toolbar at the top. This auto-resolves sections where only one side made changes. Check the status bar at the bottom to see how many conflicts remain.

### Step 3: Resolve the Import Block

Press **F7** to jump to the first conflict -- the import block. Both sides added different standard library imports and both added the same internal import (`"taskmanager/task"`). The correct resolution includes ALL imports without duplicates.

You have two approaches:

**Approach 1 -- Accept one side and edit:**
1. Click the **`>>`** arrow in the gutter next to the left panel's import block to accept the left side's imports (`"encoding/json"`, `"fmt"`, `"os"`, `"taskmanager/task"`).
2. Click in the center panel inside the import block and manually type the missing imports: `"sort"` and `"strings"`. Place them in alphabetical order among the standard library imports.

**Approach 2 -- Accept both and clean up:**
1. Click the **`>>`** arrow for the left side's imports, then click the **`<<`** arrow for the right side's imports.
2. The center panel may now have duplicate entries (e.g., `"fmt"` and `"taskmanager/task"` appearing twice). Click in the center panel and delete the duplicate lines.

The final import block in the center panel should look like:

```go
import (
    "encoding/json"
    "fmt"
    "os"
    "sort"
    "strings"

    "taskmanager/task"
)
```

Do not worry about perfect formatting at this stage -- you will clean it up with Optimize Imports in Step 5.

### Step 4: Resolve Function Conflicts

Press **F7** to jump to the next conflict. If the function bodies conflict (they may overlap at their insertion point), both sides are adding new, independent functions. Use **Accept Both** -- click **`>>`** for the left side's functions, then **`<<`** for the right side's functions.

The final file should contain all of these functions:

From the original file:
- `PrintHeader()`
- `PrintDivider()`

From the left side (json-export):
- `ExportJSON()`
- `ImportJSON()`

From the right side (sort-and-filter):
- `SortByPriority()`
- `SortByTitle()`
- `FilterByCategory()`
- `FilterByQuery()`
- `FilterPending()`

Continue pressing **F7** and resolving any remaining conflicts until the status bar shows **"0 unresolved conflicts"**.

### Step 5: Save and Optimize Imports

1. Click the **Apply** button in the bottom-right corner of the merge tool. The file is saved and marked as resolved.

2. The file `utils/helpers.go` should now be open in the editor. If not, double-click it in the Project tool window on the left.

3. Press **Ctrl+Alt+O** (Win/Linux) or **Cmd+Option+O** (macOS) to run **Optimize Imports**. You can also reach this via the menu: **Code > Optimize Imports**. GoLand will automatically:
   - Remove any duplicate imports
   - Remove any unused imports
   - Sort imports alphabetically
   - Group standard library imports separately from internal imports (separated by a blank line)

   After running, the import block will follow Go conventions perfectly.

### Step 6: Verify Compilation

Before committing, verify the file compiles. Look at the editor -- GoLand shows red underlines under any syntax errors and red marks in the scrollbar gutter on the right.

You can also verify explicitly:

- Go to **Build > Build Project** (or press **Ctrl+F9** / **Cmd+F9**)
- Or open the terminal (**Alt+F12** / **Option+F12**) and run: `go build ./...`

If you see errors about unused imports, run **Optimize Imports** again (**Ctrl+Alt+O** / **Cmd+Option+O**).

### Step 7: Commit

Commit the merge:

**Option A -- Commit dialog:** Press **Ctrl+K** (Win/Linux) or **Cmd+K** (macOS). Verify `utils/helpers.go` is listed under **Changes**. The merge commit message is pre-filled. Click **Commit**.

**Option B -- Terminal:** Press **Alt+F12** (Win/Linux) or **Option+F12** (macOS), then run:
```bash
git add utils/helpers.go
git commit -m "merge json-export and sort-filter features"
```

### If Something Goes Wrong

- **To close the merge tool without saving:** Click **Cancel** (bottom-right, next to Apply) or press **Escape**. The conflict remains unresolved.
- **To undo a change in the merge tool:** Press **Ctrl+Z** (Win/Linux) or **Cmd+Z** (macOS) while your cursor is in the center panel.
- **To abort the merge entirely:** Go to **Git > Abort Merge** from the top menu bar, or run `git merge --abort` in the terminal (**Alt+F12** / **Option+F12**).
- **To start completely over:** Re-run the setup script:
  ```bash
  cd exercises/04-import-block-conflict
  ./setup.sh
  ```

## Understanding "Yours" vs "Theirs" Here

This is a **merge**:

- **Yours / Left** = `feature/json-export` (you are on this branch)
- **Theirs / Right** = `feature/sort-and-filter` (being merged in)

## Verification

```bash
# No conflict markers
grep -c "<<<<<<" utils/helpers.go   # Should be 0

# Code compiles
go build ./...

# All imports present (no duplicates)
grep -A10 "^import" utils/helpers.go

# All functions present
grep "^func " utils/helpers.go
# Should list: PrintHeader, PrintDivider, ExportJSON, ImportJSON,
#              SortByPriority, SortByTitle, FilterByCategory, FilterByQuery, FilterPending

# Run optimize imports to verify (should produce no changes)
# In GoLand: Ctrl+Alt+O / Cmd+Option+O
```

## Deep Dive: Import Management in Go

### Why Import Conflicts Are So Common

In Go, the import block is usually at the top of every file, and virtually every code change adds or removes imports. When two branches add different functionality to the same file, the import blocks will almost certainly conflict.

### Go's Import Rules

Go is strict about imports:

- **Unused imports are a compilation error.** You cannot have `import "os"` if nothing in the file uses the `os` package. GoLand underlines unused imports in gray and offers a quick-fix to remove them.
- **Duplicate imports are a compilation error.** You cannot import the same package twice.
- **Import order is a convention, not a requirement.** The compiler does not care about order, but `goimports` and `gofmt` enforce alphabetical sorting with group separators.

### GoLand's Import Handling

GoLand manages imports intelligently:

- **Auto-import**: When you type a function name from an unimported package (e.g., `json.Marshal`), GoLand offers to add the import automatically (press Alt+Enter).
- **Optimize Imports** (Ctrl+Alt+O / Cmd+Option+O): Adds missing imports, removes unused ones, and sorts them according to Go conventions.
- **On save**: You can configure GoLand to optimize imports automatically on save via **Settings > Tools > Actions on Save > Optimize imports**.

### Strategy for Import Conflicts

For import block conflicts, follow this simple strategy:

1. Accept one side (or Accept Both)
2. Manually ensure all needed imports are present
3. Run **Optimize Imports** to clean up

Do not spend time manually sorting or deduplicating imports -- let GoLand handle it. Your time is better spent on the actual code conflicts.

### Import Groups in Go

The Go community convention for import groups is:

```go
import (
    // Standard library
    "fmt"
    "os"

    // Third-party packages
    "github.com/some/package"

    // Internal/project packages
    "taskmanager/task"
)
```

GoLand's Optimize Imports follows this convention automatically.

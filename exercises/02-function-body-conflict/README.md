# Exercise 02: Function Body Conflict

## Concept

This exercise presents a conflict where two branches have completely rewritten the same function with different implementations. Unlike Exercise 01 where only single lines differed, here the **entire function body** is different on each side.

This is a common real-world scenario: two developers independently rewrite the same function -- one uses `fmt.Sprintf` for detailed output, the other uses `strings.Builder` for colored terminal output. You cannot simply "accept left" or "accept right" without understanding what each implementation does and deciding which approach (or combination) is correct.

## Setup

```bash
cd exercises/02-function-body-conflict
./setup.sh
```

Open `workspace/exercise-02` in GoLand.

## What Happened

1. **Initial commit**: `task/task.go` with a simple `FormatTask` that returns `"[ ] #1: Title"` format
2. **Branch `feature/detailed-format`**: Rewrites `FormatTask` to use `fmt.Sprintf` with multi-line output including priority labels (e.g., `"Task #1 [HIGH]\n  Title: ...\n  Priority: HIGH\n  Status: PENDING"`)
3. **Branch `feature/colored-format`**: Rewrites `FormatTask` to use `strings.Builder` with ANSI color codes for terminal output (e.g., colored status, priority indicators like `!!!`)
4. **Merge attempt**: While on `feature/detailed-format`, attempted to merge `feature/colored-format`

Both branches rewrote the `FormatTask` function body entirely, plus each added different helper functions and constants.

## What the Conflict Looks Like

The conflict spans a large portion of `task/task.go`. You will see:

- Conflicting import blocks (`"fmt"` only vs `"fmt"` + `"strings"`)
- Conflicting constant definitions (priority labels vs ANSI color codes)
- Conflicting helper functions (`priorityLabel` vs `priorityColor`)
- The entire `FormatTask` function body in conflict

This is much more complex than a single-line conflict. The two implementations have fundamentally different approaches.

## Shortcuts and UI Elements Used in This Exercise

| Action | Menu Path | Keyboard Shortcut |
|--------|-----------|-------------------|
| Resolve conflicts | **Git > Resolve Conflicts...** | — |
| Open Terminal | **View > Tool Windows > Terminal** | **Alt+F12** (Win/Linux) / **Option+F12** (macOS) |
| Commit changes | **Git > Commit...** | **Ctrl+K** (Win/Linux) / **Cmd+K** (macOS) |
| Apply non-conflicting changes | Magic wand icon in merge tool toolbar | — |
| Jump to next difference | — | **F7** |
| Jump to previous difference | — | **Shift+F7** |
| Undo in center panel | — | **Ctrl+Z** (Win/Linux) / **Cmd+Z** (macOS) |

## Resolution Flow

```
  GoLand → Git > Resolve Conflicts... → double-click task/task.go
       │
       ▼
  Click ✨ (Apply Non-Conflicting Changes)
       │
       ▼
  Large conflict region (entire function body)
       │
       ├── Accept Left (>> for all): keep fmt.Sprintf version
       ├── Accept Right (<< for all): keep strings.Builder version
       └── Edit center panel: combine both approaches manually
       │
       ▼
  Click [Apply] → Ctrl+K/Cmd+K → [Commit] → Done ✓
```

## Step-by-Step: Resolving in GoLand

### Step 1: Open the Merge Dialog

Go to the top menu bar and click **Git > Resolve Conflicts...**

A dialog titled **"Conflicts"** appears in the center of the screen. You will see one file listed:

- `task/task.go` -- labeled **"Modified in both"**

On the right side of the dialog you will see buttons: **Accept Yours**, **Accept Theirs**, and **Merge...**

### Step 2: Open the Three-Way Merge Tool

Double-click `task/task.go` in the conflict list, or select it and click **Merge...**

GoLand opens the three-way merge tool with three side-by-side panels:

- **Left panel ("Yours")**: Shows the `feature/detailed-format` version. Scroll through it and notice: it imports only `"fmt"`, defines a `priorityLabel()` helper that returns `"LOW"`, `"MEDIUM"`, `"HIGH"`, and has a `FormatTask` that uses `fmt.Sprintf` with a multi-line format string.
- **Right panel ("Theirs")**: Shows the `feature/colored-format` version. Scroll through it and notice: it imports `"fmt"` and `"strings"`, defines ANSI color constants (`ColorRed`, `ColorGreen`, etc.), a `priorityColor()` helper, and a `FormatTask` that uses `strings.Builder` with colored terminal output.
- **Center panel ("Result")**: The final merged output. Partially filled with content both sides agree on.

Red-highlighted regions are conflicting changes. Green-highlighted regions are non-conflicting changes from one side only.

### Step 3: Apply Non-Conflicting Changes

In the merge tool toolbar at the top, click the **"Apply Non-Conflicting Changes"** button (magic wand icon). This resolves the parts both sides agree on (the `Task` struct, `NewTask`, and `Complete` functions). The green-highlighted regions fill into the center panel.

After clicking, check the status bar at the bottom -- it will show the number of remaining unresolved conflicts (red regions).

### Step 4: Decide Your Resolution Strategy

You have several valid approaches:

**Option A -- Accept Left:** Click the **`>>`** arrow buttons next to every red-highlighted region in the left panel gutter. This keeps the `fmt.Sprintf` version and discards colored output.

**Option B -- Accept Right:** Click the **`<<`** arrow buttons next to every red-highlighted region in the right panel gutter. This keeps the `strings.Builder` colored version and discards the detailed format.

**Option C -- Combine both** (most realistic and recommended): Manually edit the center panel to create a version that uses `strings.Builder` for efficiency AND includes detailed priority labels AND colored output.

For this exercise, try **Option C**. You will work through each conflict region:

1. **Import block**: You need both `"fmt"` and `"strings"`. Find the import conflict (red region near the top). Click the **`>>`** arrow to accept the left side's import, then click in the center panel and manually add `"strings"` to the import list. Or click `<<` to accept the right side and verify `"fmt"` is present.
2. **Constants/helpers**: Accept the ANSI color constants from the right side by clicking **`<<`** for that region. Accept the `priorityLabel` helper from the left side by clicking **`>>`** for that region. Also accept the `priorityColor` helper from the right side with **`<<`**.
3. **`FormatTask` function**: This is the main conflict. You will edit this manually in the next step.

Use **F7** to jump between conflict regions. The status bar at the bottom shows how many remain.

### Step 5: Edit the Center Panel for FormatTask

For the `FormatTask` conflict region, click directly in the center panel where the function should appear. A text cursor appears. Type (or paste) a combined implementation:

```go
func FormatTask(t Task) string {
    var b strings.Builder

    if t.Done {
        b.WriteString(ColorGreen)
        b.WriteString("[DONE] ")
    } else {
        b.WriteString(ColorYellow)
        b.WriteString("[TODO] ")
    }

    b.WriteString(fmt.Sprintf("#%-4d ", t.ID))

    color := priorityColor(t.Priority)
    b.WriteString(color)
    b.WriteString(fmt.Sprintf("[%s] ", priorityLabel(t.Priority)))

    b.WriteString(ColorReset)
    b.WriteString(t.Title)

    return b.String()
}
```

If you make a typing mistake, press **Ctrl+Z** (Win/Linux) or **Cmd+Z** (macOS) to undo within the center panel.

After editing, the status bar at the bottom should show **"0 unresolved conflicts"**.

### Step 6: Save and Commit

1. Click the **Apply** button in the bottom-right corner of the merge tool. The merged result is saved to `task/task.go` and the file is marked as resolved. The merge tool closes.

2. Commit the merge using one of these methods:

   **Option A -- Commit dialog:** Press **Ctrl+K** (Win/Linux) or **Cmd+K** (macOS). In the Commit dialog, `task/task.go` appears under **Changes**. GoLand has pre-filled a merge commit message. Click **Commit**.

   **Option B -- Terminal:** Press **Alt+F12** (Win/Linux) or **Option+F12** (macOS) to open the terminal, then run:
   ```bash
   git add task/task.go
   git commit -m "merge colored and detailed format implementations"
   ```

### If Something Goes Wrong

- **To close the merge tool without saving:** Click **Cancel** (bottom-right, next to Apply) or press **Escape**. The conflict remains unresolved and you can reopen the merge tool from **Git > Resolve Conflicts...**
- **To undo a change in the merge tool:** Press **Ctrl+Z** (Win/Linux) or **Cmd+Z** (macOS) while your cursor is in the center panel.
- **To abort the merge entirely:** Go to **Git > Abort Merge** from the top menu bar, or run `git merge --abort` in the terminal (**Alt+F12** / **Option+F12**).
- **To start completely over:** Re-run the setup script:
  ```bash
  cd exercises/02-function-body-conflict
  ./setup.sh
  ```

## Understanding "Yours" vs "Theirs" Here

This is a **merge** operation:

- **Yours / Left** = `feature/detailed-format` (the branch you are on)
- **Theirs / Right** = `feature/colored-format` (the branch being merged in)

## Verification

```bash
# No conflict markers remain
grep -c "<<<<<<" task/task.go   # Should be 0 or "no match"

# Code compiles
go build ./...

# Check that FormatTask exists and is not empty
grep -A5 "func FormatTask" task/task.go

# Check git log shows the merge commit
git log --oneline --graph -5
```

## Deep Dive: Function-Level Conflicts

When git encounters a conflict, it works at the **line level**, not the function level. Git does not understand Go syntax -- it does not know what a "function" is. It simply sees that lines N through M differ between the two branches.

This means:

1. **A function rewrite looks like a single large conflict.** Git sees a block of consecutive changed lines, not "the FormatTask function was rewritten."

2. **Helper functions may or may not conflict.** If Branch A adds `priorityLabel()` at line 30 and Branch B adds `priorityColor()` at line 30, they conflict even though they are different functions -- because they occupy the same line range.

3. **Context matters.** Git uses a few lines of surrounding context to match up changes. If both branches add code at the same location (e.g., both add a helper function right after the constants), git sees them as overlapping changes.

### Why "Accept Both" Sometimes Works

For additive changes (both sides add NEW, independent code at the same location), "Accept Both" can work. But for competing rewrites of the SAME function, "Accept Both" would produce a file with two versions of `FormatTask`, which would not compile.

**Rule of thumb**: Use "Accept Both" when changes are additive (new fields, new functions, new imports). Use manual editing when changes are alternative implementations of the same thing.

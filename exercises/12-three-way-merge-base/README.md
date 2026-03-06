# Exercise 12: Three-Way Merge -- Understanding the Base

## Concept

This is the capstone exercise. It teaches you to use the **merge base** -- the common ancestor of both branches -- to make informed conflict resolution decisions. Without understanding the base, you are guessing. With the base, you can see exactly what each side **intended** to change.

The three-way merge algorithm is the foundation of all git conflict resolution. Every conflict you have resolved in the previous 11 exercises used this algorithm, but this exercise makes it explicit.

## Setup

```bash
cd exercises/12-three-way-merge-base
./setup.sh
```

Open `workspace/exercise-12` in GoLand.

## What Happened

1. **Initial commit (the merge base)**: `ValidateTask()` with only one check: title is not empty
2. **Branch `feature/strict-validation`**: Changed `ValidateTask()` to check title min length (3), max length (200), uppercase first letter, and description max length (1000). Added `"unicode"` import.
3. **Branch `feature/comprehensive-validation`**: Changed `ValidateTask()` to check title not "untitled", no consecutive spaces, priority range (1-5), and positive ID. Added `MinPriority`/`MaxPriority` constants and `SetPriority()` method.
4. **Merge attempt**: While on `feature/strict-validation`, attempted to merge `feature/comprehensive-validation`

## The Three Versions

### The Base (merge base -- the common ancestor)

```go
func ValidateTask(t Task) error {
    if strings.TrimSpace(t.Title) == "" {
        return fmt.Errorf("title cannot be empty")
    }
    return nil
}
```

This is what the function looked like BEFORE either branch touched it. You can view it with:

```bash
git show $(git merge-base feature/strict-validation feature/comprehensive-validation):task/task.go
```

### Branch A (Yours -- feature/strict-validation)

```go
func ValidateTask(t Task) error {
    title := strings.TrimSpace(t.Title)
    if title == "" {
        return fmt.Errorf("title cannot be empty")
    }
    if len(title) < 3 { ... }
    if len(title) > 200 { ... }
    if !unicode.IsUpper(rune(title[0])) { ... }
    if len(t.Description) > 1000 { ... }
    return nil
}
```

**What A changed compared to the base**: Kept the empty check, ADDED min/max length checks, ADDED uppercase check, ADDED description validation.

### Branch B (Theirs -- feature/comprehensive-validation)

```go
func ValidateTask(t Task) error {
    title := strings.TrimSpace(t.Title)
    if title == "" {
        return fmt.Errorf("title cannot be empty")
    }
    if title == "untitled" || title == "Untitled" { ... }
    if strings.Contains(title, "  ") { ... }
    if t.Priority < MinPriority || t.Priority > MaxPriority { ... }
    if t.ID <= 0 { ... }
    return nil
}
```

**What B changed compared to the base**: Kept the empty check, ADDED "untitled" check, ADDED double-space check, ADDED priority validation, ADDED ID validation.

## Why the Base Matters

Without the base, you see two different functions and have to guess which parts to keep. With the base, you can see that:

1. **Both sides kept** the "title cannot be empty" check. (Neither side removed it.)
2. **Side A added** min-length, max-length, uppercase, and description checks. (These did not exist in the base.)
3. **Side B added** "untitled" check, double-space check, priority, and ID checks. (These did not exist in the base.)
4. **Neither side removed anything** from the base. They only added new checks.

This tells you the correct resolution is to include ALL checks from both sides. There is no competing intent -- both sides wanted to make validation stricter, just in different ways.

If Side A had REMOVED the empty-title check and replaced it with something else, while Side B MODIFIED the empty-title check, the resolution would be much harder. You would need to understand WHY Side A removed it.

## Shortcuts and UI Elements Used in This Exercise

| Action | Menu Path | Keyboard Shortcut |
|--------|-----------|-------------------|
| Resolve conflicts | **Git > Resolve Conflicts...** | — |
| Open Git tool window (Log tab) | **View > Tool Windows > Git** | **Alt+9** (Win/Linux) / **Cmd+9** (macOS) |
| Open Terminal | **View > Tool Windows > Terminal** | **Alt+F12** (Win/Linux) / **Option+F12** (macOS) |
| Commit changes | **Git > Commit...** | **Ctrl+K** (Win/Linux) / **Cmd+K** (macOS) |
| Apply non-conflicting changes | Magic wand icon in merge tool toolbar | — |
| Jump to next conflict | — | **F7** |
| Jump to previous conflict | — | **Shift+F7** |
| Undo in center panel | — | **Ctrl+Z** (Win/Linux) / **Cmd+Z** (macOS) |

## Resolution Flow

```
  FIRST: Open terminal (Alt+F12 / Option+F12)
       │
       ▼
  ┌────────────────────────────────────────────────────┐
  │  Examine all three versions:                       │
  │  git show :1:task/validate.go   ← BASE (original) │
  │  git show :2:task/validate.go   ← OURS (left)     │
  │  git show :3:task/validate.go   ← THEIRS (right)  │
  │                                                    │
  │  Compare each to base to understand INTENT         │
  └────────────────────────────────────────────────────┘
       │
       ▼
  Git > Resolve Conflicts... → double-click task/validate.go
       │
       ▼
  Click ✨ → edit center panel → combine ALL checks from both
       │
       ▼
  Click [Apply] → Ctrl+K/Cmd+K → [Commit] → Done ✓
```

## Step-by-Step: Resolving in GoLand

### Step 1: View the Merge Base (Optional but Educational)

Before opening the merge tool, view the original file that both branches started from. Press **Alt+F12** (Win/Linux) or **Option+F12** (macOS) to open the terminal, then run:

```bash
git show $(git merge-base feature/strict-validation feature/comprehensive-validation):task/task.go
```

This prints the merge base version of the file. You will see a simple `ValidateTask()` with only one check: title is not empty. This is the common starting point. Understanding this base is the key insight of this exercise -- it tells you what each branch INTENDED to change.

### Step 2: Open the Three-Way Merge Tool

Go to the top menu bar and click **Git > Resolve Conflicts...**

A dialog titled **"Conflicts"** appears. You will see one file listed:

- `task/task.go` -- labeled **"Modified in both"**

Double-click `task/task.go`, or select it and click **Merge...**

GoLand opens the three-way merge tool with three panels:

- **Left panel ("Yours")**: Branch A's version (`feature/strict-validation`). Scroll through and notice: it imports `"unicode"`, and `ValidateTask()` checks title min length (3), max length (200), uppercase first letter, and description max length (1000).
- **Right panel ("Theirs")**: Branch B's version (`feature/comprehensive-validation`). Scroll through and notice: it has `MinPriority`/`MaxPriority` constants, `SetPriority()` method, and `ValidateTask()` checks title not "untitled", no consecutive spaces, priority range (1-5), and positive ID.
- **Center panel ("Result")**: The final merged output.

The **highlighting in each side panel** tells you what changed compared to the merge base:
- **Red regions** = changes that conflict with the other side
- **Green regions** = changes from only one side (non-conflicting)
- **Blue regions** = identical changes on both sides

Some versions of GoLand have a **"Show Base"** button in the merge tool toolbar (look for a "B" icon). If available, click it -- it adds a fourth pane showing the original file before either branch touched it.

### Step 3: Apply Non-Conflicting Changes

Click the **"Apply Non-Conflicting Changes"** button (magic wand icon) in the merge tool toolbar. This resolves green-highlighted regions automatically: imports, the `NewTask` function, `Complete`, and any other sections where only one side made changes.

Check the status bar at the bottom to see how many conflicts remain.

### Step 4: Resolve the Import Block

Press **F7** to jump to the first conflict (if the import block was not already resolved). Branch A adds `"unicode"`. Branch B does not add new imports. The correct resolution includes all imports:

```go
import (
    "fmt"
    "strings"
    "unicode"
)
```

If this was already resolved by "Apply Non-Conflicting Changes" (since only one side added `"unicode"`), move on. Otherwise, click the **`>>`** arrow to accept the left side's imports.

### Step 5: Resolve the Constants

Press **F7** to jump to the next conflict or unresolved region. Branch B adds `MinPriority` and `MaxPriority` constants. Branch A does not have them. Click the **`<<`** arrow to accept Branch B's constants from the right panel.

If these were already accepted by "Apply Non-Conflicting Changes," move on.

### Step 6: Resolve the ValidateTask Function

Press **F7** to jump to the main conflict -- the `ValidateTask()` function. This is the core of the exercise. Both sides rewrote this function with different validation checks.

Think back to the merge base: the original function only checked for empty title. Both branches ADDED new checks without removing anything. This tells you the correct resolution is to include ALL checks from both sides.

Click in the center panel at the `ValidateTask` location. You can start by clicking **`>>`** to accept the left side as a base, then manually add the right side's checks. Or type the full combined version:

```go
func ValidateTask(t Task) error {
    // Title validation (from both branches)
    title := strings.TrimSpace(t.Title)
    if title == "" {
        return fmt.Errorf("title cannot be empty")
    }
    if len(title) < 3 {
        return fmt.Errorf("title must be at least 3 characters (got %d)", len(title))
    }
    if len(title) > 200 {
        return fmt.Errorf("title must be at most 200 characters (got %d)", len(title))
    }
    if !unicode.IsUpper(rune(title[0])) {
        return fmt.Errorf("title must start with an uppercase letter")
    }
    if title == "untitled" || title == "Untitled" {
        return fmt.Errorf("title cannot be 'untitled'")
    }
    if strings.Contains(title, "  ") {
        return fmt.Errorf("title cannot contain consecutive spaces")
    }

    // Description validation (from Branch A)
    if len(t.Description) > 1000 {
        return fmt.Errorf("description must be at most 1000 characters (got %d)", len(t.Description))
    }

    // Priority validation (from Branch B)
    if t.Priority < MinPriority || t.Priority > MaxPriority {
        return fmt.Errorf("priority must be between %d and %d (got %d)", MinPriority, MaxPriority, t.Priority)
    }

    // ID validation (from Branch B)
    if t.ID <= 0 {
        return fmt.Errorf("task ID must be positive (got %d)", t.ID)
    }

    return nil
}
```

Use **Ctrl+Z** / **Cmd+Z** to undo typing mistakes in the center panel.

### Step 7: Resolve the String Method

Press **F7** to jump to the next conflict (if any). Branch A enhanced `String()` to show the description. Branch B kept the original `String()` unchanged. Since Branch A CHANGED it and Branch B did NOT (relative to the base), the three-way merge algorithm says: take the changed version.

This may have been resolved automatically by "Apply Non-Conflicting Changes" in Step 3. If not, click the **`>>`** arrow to accept Branch A's `String()` from the left panel.

### Step 8: Verify Branch B's SetPriority Method

Press **F7** to check for any remaining conflicts. Branch B added a `SetPriority()` method. This is a new function that should not conflict with anything. Verify it appears in the center panel. If it was not already resolved, accept it with **`<<`**.

The status bar at the bottom should show **"0 unresolved conflicts"**.

### Step 9: Save and Commit

1. Click the **Apply** button in the bottom-right corner of the merge tool. The file is saved and marked as resolved.

2. Commit the merge:

   **Option A -- Commit dialog:** Press **Ctrl+K** (Win/Linux) or **Cmd+K** (macOS). Verify `task/task.go` is listed under **Changes**. GoLand has pre-filled the merge commit message. Click **Commit**.

   **Option B -- Terminal:** Press **Alt+F12** (Win/Linux) or **Option+F12** (macOS), then run:
   ```bash
   git add task/task.go
   git commit -m "merge strict and comprehensive validation approaches"
   ```

### If Something Goes Wrong

- **To close the merge tool without saving:** Click **Cancel** (bottom-right, next to Apply) or press **Escape**. The conflict remains unresolved.
- **To undo a change in the merge tool:** Press **Ctrl+Z** (Win/Linux) or **Cmd+Z** (macOS) while your cursor is in the center panel.
- **To abort the merge entirely:** Go to **Git > Abort Merge** from the top menu bar, or run `git merge --abort` in the terminal (**Alt+F12** / **Option+F12**).
- **To start completely over:** Re-run the setup script:
  ```bash
  cd exercises/12-three-way-merge-base
  ./setup.sh
  ```

## Understanding "Ours" vs "Theirs" Here

This is a **merge**:

- **Ours / Left** = `feature/strict-validation` (you are on this branch)
- **Theirs / Right** = `feature/comprehensive-validation` (being merged in)

## Verification

```bash
# No conflict markers
grep -c "<<<<<<" task/task.go   # Should be 0

# Code compiles
go build ./...

# All validation checks present:
grep "cannot be empty" task/task.go        # Base check
grep "at least 3" task/task.go             # Branch A: min length
grep "at most 200" task/task.go            # Branch A: max length
grep "uppercase" task/task.go              # Branch A: uppercase start
grep "untitled" task/task.go               # Branch B: not "untitled"
grep "consecutive spaces" task/task.go     # Branch B: no double spaces
grep "Description" task/task.go            # Branch A: description check
grep "MinPriority" task/task.go            # Branch B: priority check
grep "must be positive" task/task.go       # Branch B: ID check

# SetPriority exists
grep "func.*SetPriority" task/task.go

# Merge commit
git log --oneline --graph -5
```

## Deep Dive: The Three-Way Merge Algorithm

### How Git Decides What Conflicts

For each line (or region) in the file, git compares three versions:

| Base | Ours | Theirs | Result |
|------|------|--------|--------|
| A | A | A | A (no change) |
| A | B | A | B (only ours changed) |
| A | A | C | C (only theirs changed) |
| A | B | C | CONFLICT (both changed differently) |
| A | B | B | B (both changed the same way) |

The algorithm:
1. If neither side changed a region: keep the base version
2. If only one side changed: take the changed version (no conflict)
3. If both sides changed to the SAME thing: take either (no conflict)
4. If both sides changed DIFFERENTLY: declare a conflict

### Why the Base Is Critical

Without the base, git would only see "ours" and "theirs." If they differ, everything would be a conflict -- even regions where only one side made a change. The base provides the reference point that determines WHAT changed on each side.

Consider this scenario:
- Base: `if title == "" { return error }`
- Ours: `if len(title) < 3 { return error }`
- Theirs: `if title == "" { return error }`

With three-way merge: Only "ours" changed this line. Take ours. No conflict.
Without the base (two-way diff): Ours and theirs differ. Conflict!

The base eliminates false conflicts and makes the algorithm much smarter.

### Viewing the Base in GoLand

GoLand's three-way merge tool sometimes provides access to the base version:

1. **Implicit base**: The highlighting in the left and right panels shows what CHANGED compared to the base. Green highlighting = added compared to base. Gray = unchanged.
2. **Explicit base**: Some GoLand versions have a "Show Base" option in the merge tool toolbar. This adds a fourth pane showing the original file.
3. **Manual inspection**: You can always view the base via the terminal:
   ```bash
   git merge-base <branch-a> <branch-b>
   git show <base-commit>:path/to/file.go
   ```

### The Merge Base in Practice

Finding the merge base is usually straightforward for simple branch structures, but can be complex when:

- Multiple merge bases exist (criss-cross merges)
- The branches have been merged and re-branched multiple times
- You are using recursive merge strategy (the default), which handles multiple merge bases

Git's default `recursive` merge strategy handles these edge cases by merging the merge bases themselves to create a virtual base. You rarely need to think about this, but knowing it happens helps you understand unusual merge behavior.

### Summary

The three-way merge is the foundation of git's conflict resolution. By understanding the base:
- You can determine what each side INTENDED to change
- You can distinguish additive changes (keep both) from competing alternatives (pick one)
- You can make informed decisions instead of guessing
- You can explain to teammates WHY a particular resolution is correct

This is the most valuable skill in git conflict resolution: understanding the intent behind the changes, not just the changes themselves.

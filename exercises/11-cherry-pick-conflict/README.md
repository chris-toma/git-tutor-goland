# Exercise 11: Cherry-Pick Conflict

## Concept

**Cherry-picking** copies a single commit from one branch and applies it to another. Unlike merge (which integrates all changes from a branch) or rebase (which replays all your commits), cherry-pick selects just ONE specific commit.

Cherry-pick conflicts are especially tricky because the cherry-picked commit may depend on **prior commits that do not exist** on the target branch. The commit was written in a specific context (after certain changes were already made), and when applied to a different context, things break.

## Setup

```bash
cd exercises/11-cherry-pick-conflict
./setup.sh
```

Open `workspace/exercise-11` in GoLand.

## What Happened

1. **Initial commit**: Basic logging package with a standalone `Log()` function
2. **Branch `feature/logging`** (4 commits, progressive):
   - Commit 1: Setup structured `Logger` type with `NewLogger()`, `SetLevel()`, mutex
   - Commit 2: Add `Logf()`, `LogCommand()` methods and package-level wrappers
   - Commit 3: Add `LogError()` (with `runtime.Caller` for file/line info) and `LogFatal()`
   - Commit 4: Add performance `Timer()` method
3. **Branch `hotfix/quick-logging`** (1 commit): Added simple package-level convenience functions (`Info()`, `Warn()`, `Error()`, `Fatal()`, `SetGlobalLevel()`) -- a completely different approach from the structured Logger
4. **Cherry-pick**: Attempted to cherry-pick commit 3 ("add error logging with file/line info and LogFatal") from `feature/logging` into `hotfix/quick-logging`

### Why It Conflicts

Commit 3 (the cherry-picked commit) adds `LogError()` and `LogFatal()` as methods on the `Logger` struct, and calls `l.Logf()`. But on the `hotfix/quick-logging` branch:

- The `Logger` struct does not exist (it was added in commit 1)
- The `Logf()` method does not exist (it was added in commit 2)
- The `"runtime"` import was not present
- The branch has its own `Fatal()` function that conflicts with `LogFatal()`

The cherry-picked commit was designed to work in a context that does not exist on this branch.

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
| Cherry-pick a commit | Right-click commit in Git Log > **Cherry-Pick** | — |

## Resolution Flow

```
  GoLand (cherry-pick in progress, conflict!)
       │
       ▼
  Git > Resolve Conflicts... → double-click logging/logger.go
       │
       ▼
  ┌──────────────────────────────────────────────┐
  │  Left = hotfix branch (simple functions)     │
  │  Right = cherry-picked commit (Logger-based) │
  │                                              │
  │  Cannot just Accept Right — context differs! │
  │  Must ADAPT cherry-picked code to hotfix.    │
  └──────────────────────────────────────────────┘
       │
       ▼
  Edit center panel: keep hotfix code + add adapted LogError
       │
       ▼
  Click [Apply] → Ctrl+K/Cmd+K → [Commit] → Done ✓
```

## Step-by-Step: Resolving in GoLand

### Step 1: Open the Merge Dialog

Go to the top menu bar and click **Git > Resolve Conflicts...**

A dialog titled **"Conflicts"** appears. You will see one file listed:

- `logging/logger.go` -- labeled **"Modified in both"**

Double-click `logging/logger.go`, or select it and click **Merge...**

GoLand opens the three-way merge tool with three panels.

### Step 2: Understand the Context Mismatch

Read both panels carefully -- this is a cherry-pick, and the context mismatch is the key challenge:

- **Left panel ("Yours")**: The `hotfix/quick-logging` branch. You will see simple package-level functions: a `currentLevel` variable, `Log()`, `Info()`, `Warn()`, `Error()`, `Fatal()`, `SetGlobalLevel()`, and `levelPrefix()`. There is no `Logger` struct.
- **Right panel ("Theirs")**: The cherry-picked commit applied on top of the full `feature/logging` history. You will see the `Logger` struct, `NewLogger()`, `SetLevel()`, `Logf()`, `LogCommand()`, AND the cherry-picked additions: `LogError()` (with `runtime.Caller` for file/line info) and `LogFatal()`. This panel shows a file that evolved through commits 1, 2, AND 3 -- but you only cherry-picked commit 3's diff.
- **Center panel ("Result")**: The final merged output.

The right panel looks radically different from the left because the cherry-picked commit depends on infrastructure (the Logger struct, Logf method) that does not exist on this branch.

### Step 3: Decide Your Approach

You have two options:

**Option A -- Adapt the cherry-picked feature to the hotfix's style** (recommended): Keep the hotfix's simple package-level function approach. Add a `LogError` function adapted to use the package-level `Log()` instead of the `Logger` method. Do NOT introduce the `Logger` struct. This is the realistic hotfix approach -- minimum change to solve the problem.

**Option B -- Pull in the structured Logger** (much more work): Accept the `Logger` struct from the right side and reconcile it with the hotfix's convenience functions. This is complex and rarely the right choice for a hotfix.

For this exercise, use **Option A**.

### Step 4: Resolve the Conflict

**Step 4a:** Click the **"Apply Non-Conflicting Changes"** button (magic wand icon) in the merge tool toolbar. This resolves any green-highlighted regions.

**Step 4b:** Start with the hotfix's version as your base. Press **F7** to jump to the first conflict region. For most conflict regions, click the **`>>`** arrow to accept the left side (the hotfix's existing code). This keeps: `SetGlobalLevel`, `Log`, `Info`, `Warn`, `Error`, `Fatal`, `levelPrefix`.

**Step 4c:** For the import block conflict, click the **`>>`** arrow to accept the left side's imports. Then click in the center panel's import block and manually add `"runtime"` (needed by the `LogError` function you will add). The import block should include `"fmt"`, `"os"`, `"runtime"`, and any others the hotfix already uses.

**Step 4d:** After accepting the left side for all conflict regions, you need to add the adapted `LogError` function. Scroll to the end of the functions in the center panel, click to place your cursor, and type:

```go
// LogError logs an error with file and line number information.
func LogError(err error, context string) {
    if err == nil {
        return
    }
    _, file, line, ok := runtime.Caller(1)
    location := "unknown"
    if ok {
        location = fmt.Sprintf("%s:%d", file, line)
    }
    Log(LevelError, fmt.Sprintf("%s: %v (at %s)", context, err, location))
}
```

This adapts the cherry-picked commit's feature (error logging with file/line info) to use the hotfix branch's `Log()` function instead of the Logger struct's `Logf()` method.

**Step 4e:** Press **F7** to check for any remaining conflicts. The status bar at the bottom should show **"0 unresolved conflicts"**.

### Step 5: Save and Complete the Cherry-Pick

**Step 5a:** Click the **Apply** button in the bottom-right corner of the merge tool. The file is saved and marked as resolved.

**Step 5b:** Complete the cherry-pick by committing. Unlike rebase, cherry-pick uses a regular commit (though `git cherry-pick --continue` also works):

**Option A -- Commit dialog:** Press **Ctrl+K** (Win/Linux) or **Cmd+K** (macOS). In the Commit dialog, `logging/logger.go` appears under **Changes**. Edit the commit message to something like: **"cherry-pick error logging: add LogError with file/line info"**. Click **Commit**.

**Option B -- Terminal:** Press **Alt+F12** (Win/Linux) or **Option+F12** (macOS) and run:
```bash
git add logging/logger.go
git commit -m "cherry-pick error logging: add LogError with file/line info"
```

### Reference: How to Cherry-Pick via Git Log in GoLand

For future exercises or real projects, here is how to initiate a cherry-pick entirely within GoLand:

1. Press **Alt+9** (Win/Linux) or **Cmd+9** (macOS) to open the **Git** tool window.
2. Click the **Log** tab.
3. At the top of the Log tab, find the branch filter dropdown. Switch it to **All Branches** (or select the specific branch you want to pick from) so that all branches are visible.
4. Scroll through the log and find the commit you want to cherry-pick (e.g., on the `feature/logging` branch).
5. Right-click the commit. A context menu appears.
6. Click **Cherry-Pick**.
7. GoLand applies the commit to your current branch. If a conflict occurs, the Conflicts dialog opens automatically.

### If Something Goes Wrong

- **To close the merge tool without saving:** Click **Cancel** (bottom-right, next to Apply) or press **Escape**. The conflict remains unresolved.
- **To undo a change in the merge tool:** Press **Ctrl+Z** (Win/Linux) or **Cmd+Z** (macOS) while your cursor is in the center panel.
- **To abort the cherry-pick entirely:** Open the terminal (**Alt+F12** / **Option+F12**) and run `git cherry-pick --abort`. This returns your branch to the state before the cherry-pick started.
- **To start completely over:** Re-run the setup script:
  ```bash
  cd exercises/11-cherry-pick-conflict
  ./setup.sh
  ```

## Understanding "Ours" vs "Theirs" Here

Cherry-pick follows the same convention as merge (NOT rebase):

- **Ours / Left** = `hotfix/quick-logging` (the branch you are ON)
- **Theirs / Right** = The cherry-picked commit (from `feature/logging`)

This is intuitive -- "ours" is your current branch, "theirs" is the incoming change.

## Verification

```bash
# No conflict markers
grep -c "<<<<<<" logging/logger.go   # Should be 0

# Code compiles
go build ./...

# LogError function exists
grep "func LogError" logging/logger.go

# runtime import exists (needed for Caller)
grep "runtime" logging/logger.go

# Original hotfix functions still exist
grep "func Info\|func Warn\|func Error\|func Fatal" logging/logger.go

# Check git log -- should show the cherry-pick commit
git log --oneline -5
```

## Deep Dive: Cherry-Pick vs Merge vs Rebase

### How Cherry-Pick Works Internally

`git cherry-pick <commit>` does the following:

1. Finds the diff between `<commit>` and its parent
2. Applies that diff to the current branch
3. Creates a new commit with the same message (but a new hash)

Cherry-pick does NOT bring over the parent commit or any prior history. It only applies the specific changes made in that one commit.

### The Context Problem

This is the fundamental challenge with cherry-pick. A commit's diff assumes a certain context:

- The commit adds `LogError()` that calls `l.Logf(...)` -- this assumes `Logf` already exists
- The commit adds `"runtime"` to the import block -- this assumes the import block has a certain structure
- The commit adds methods to `Logger` -- this assumes the `Logger` struct exists

When you cherry-pick into a branch where that context is different, git cannot cleanly apply the diff. The surrounding lines do not match, the functions being called do not exist, and the data types are different.

### When to Use Cherry-Pick

- **Hotfixes**: A bug fix on `main` needs to be applied to a release branch
- **Selective features**: You want ONE specific commit from a large feature branch
- **Backporting**: Applying a fix from a newer version to an older supported version

### When NOT to Use Cherry-Pick

- **Multiple related commits**: If the commits depend on each other, use merge or rebase instead
- **Ongoing collaboration**: Cherry-picking creates duplicate commits (same change, different hash), which can cause confusion later if the original branch is merged
- **Large changes**: If the commit touches many files and depends on significant prior context, cherry-pick will be painful

### Cherry-Pick and Duplicate Commits

If you cherry-pick commit X from `feature` to `main`, and then later merge `feature` into `main`, git may see the same change appearing twice. Modern git is usually smart enough to handle this (it detects that the changes are equivalent), but it can occasionally cause unexpected conflicts.

To avoid this, some teams use cherry-pick only for hotfixes to release branches that will never be merged back, or they immediately merge the hotfix branch back into the development branch.

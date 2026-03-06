# Exercise 08: Simple Rebase Conflict

## Concept

This exercise introduces your first **rebase conflict**. Rebasing replays your commits on top of another branch, rewriting history to create a linear sequence. When a replayed commit conflicts with the new base, you must resolve the conflict -- but there is a critical twist:

**During a rebase, "ours" and "theirs" are SWAPPED compared to a merge.**

This is the single most confusing aspect of git conflict resolution, and this exercise exists specifically to teach you how it works and why.

## Setup

```bash
cd exercises/08-simple-rebase
./setup.sh
```

Open `workspace/exercise-08` in GoLand.

## What Happened

1. **Initial commit**: `task/store.go` with `TaskStore`, `Add()`, `List()`, `Complete()`
2. **Created `feature/filter-tasks`** branch from initial commit
3. **On `main`**: Added `Search()` and `Count()` methods, added `"strings"` import
4. **On `feature/filter-tasks`**: Added `FilterByPriority()`, `FilterPending()`, `FilterCompleted()`, `Delete()` methods
5. **Rebase attempt**: While on `feature/filter-tasks`, ran `git rebase main`

The rebase tries to replay the feature branch's commit on top of main's updated state. Since both branches modified `task/store.go` (adding different methods in overlapping regions), a conflict occurs.

## The Ours/Theirs Swap -- READ THIS CAREFULLY

### During a Merge (`git merge feature` while on `main`):
- **Ours** = `main` (the branch you are ON)
- **Theirs** = `feature` (the branch being merged IN)

### During a Rebase (`git rebase main` while on `feature`):
- **Ours** = `main` (the branch you are rebasing ONTO) -- NOT your branch!
- **Theirs** = `feature` (YOUR commits being replayed) -- NOT the "other" branch!

### Why This Happens

When you run `git rebase main` while on `feature/filter-tasks`, here is what git does internally:

1. Checks out `main` (this becomes the starting point)
2. Takes your first commit from `feature/filter-tasks`
3. Tries to apply (replay) it on top of `main`
4. If there is a conflict at step 3:
   - "Ours" = `main` (because git checked it out in step 1)
   - "Theirs" = your commit (because git is applying it as a patch)

From git's perspective at the moment of conflict, it IS on `main` and it is trying to apply an incoming change (your commit). So `main` is "ours" and your commit is "theirs" -- even though you initiated the rebase from your branch.

### In GoLand's Three-Way Merge Tool During This Rebase:

- **Left panel (Yours/Ours)** = `main`'s version (with `Search()` and `Count()`)
- **Right panel (Theirs)** = Your `feature/filter-tasks` commit (with filters and `Delete()`)

This is the **opposite** of what you would expect. Your code is on the RIGHT, not the left.

## Shortcuts and UI Elements Used in This Exercise

| Action | Menu Path | Keyboard Shortcut |
|--------|-----------|-------------------|
| Resolve conflicts | **Git > Resolve Conflicts...** | — |
| Continue rebase | **Git > Continue Rebase** | — |
| Abort rebase | **Git > Abort Rebase** | — |
| Open Git tool window | **View > Tool Windows > Git** | **Alt+9** (Win/Linux) / **Cmd+9** (macOS) |
| Open Terminal | **View > Tool Windows > Terminal** | **Alt+F12** (Win/Linux) / **Option+F12** (macOS) |
| Apply non-conflicting changes | Magic wand icon in merge tool toolbar | — |
| Jump to next conflict | — | **F7** |
| Jump to previous conflict | — | **Shift+F7** |
| Undo in center panel | — | **Ctrl+Z** (Win/Linux) / **Cmd+Z** (macOS) |

## Resolution Flow

```
  GoLand (rebase in progress — check bottom-right for "Rebasing")
       │
       ▼
  ┌──────────────────────────────────────────────────┐
  │  PANELS ARE SWAPPED:                             │
  │  Left ("Yours")  = main (NOT your feature!)      │
  │  Right ("Theirs") = YOUR feature code             │
  └──────────────────────────────────────────────────┘
       │
       ▼
  Git > Resolve Conflicts... → double-click task/store.go
       │
       ▼
  Click ✨ → resolve conflicts (Accept Both for methods)
       │
       ▼
  Click [Apply]
       │
       ▼
  Git > Continue Rebase    ← NOT Commit!
       │
       ▼
  Alt+9/Cmd+9 → Log tab → verify linear history ✓
```

## Step-by-Step: Resolving in GoLand

### Step 1: Notice the Rebase State

When you open the project in GoLand, look at the **bottom-right corner** of the IDE window. Instead of a normal branch name like `feature/filter-tasks`, you will see something like **"HEAD detached at ..."** or **"Rebasing feature/filter-tasks"**. This indicates a rebase is in progress.

You may also see a notification banner at the top of the editor saying a rebase is in progress with conflicts.

### Step 2: Open the Merge Dialog

Go to the top menu bar and click **Git > Resolve Conflicts...**

A dialog titled **"Conflicts"** appears. You will see one file listed:

- `task/store.go` -- labeled **"Modified in both"**

Double-click `task/store.go`, or select it and click **Merge...**

GoLand opens the three-way merge tool with three panels.

### Step 3: Orient Yourself -- The Ours/Theirs Swap (This Is Critical)

**Because this is a rebase, the panels are SWAPPED compared to a merge.** Read the panels carefully:

- **Left panel ("Yours")**: Look at its contents. You will see `Search()` and `Count()` methods, and a `"strings"` import. This is **`main`'s version** -- the branch you are rebasing ONTO. Even though the panel says "Yours," this is NOT your feature work.
- **Right panel ("Theirs")**: Look at its contents. You will see `FilterByPriority()`, `FilterPending()`, `FilterCompleted()`, and `Delete()` methods. This is **your actual feature work** from `feature/filter-tasks`. Even though the panel says "Theirs," this IS your code.
- **Center panel ("Result")**: The final merged output that will be saved.

**Warning:** If you click "Accept Yours" in the Conflicts dialog thinking it will keep your feature work, you will actually keep `main`'s version and LOSE your feature work. Always look at the panel contents, not just the labels.

### Step 4: Apply Non-Conflicting Changes

Click the **"Apply Non-Conflicting Changes"** button (magic wand icon) in the merge tool toolbar. This resolves the green-highlighted regions automatically. Check the status bar at the bottom for the remaining number of unresolved conflicts.

### Step 5: Resolve the Conflicts

Press **F7** to jump to the first unresolved conflict.

The correct resolution includes ALL methods from both sides -- this is an additive scenario:

- From the left panel (main): `Search()`, `Count()`
- From the right panel (your feature): `FilterByPriority()`, `FilterPending()`, `FilterCompleted()`, `Delete()`

For each conflict region, use "Accept Both":
1. Click the **`>>`** arrow in the left gutter to accept the left side's content.
2. Click the **`<<`** arrow in the right gutter to accept the right side's content.
3. Press **F7** to jump to the next conflict and repeat.

For the import block conflict, make sure `"strings"` is included in the center panel (it is needed by the `Search()` method from main). If the import conflict is a separate region, accept whichever side has `"strings"` and manually add any other missing imports.

When the status bar shows **"0 unresolved conflicts"**, you are done.

### Step 6: Save the Resolution

Click the **Apply** button in the bottom-right corner of the merge tool. The file is saved and marked as resolved. The merge tool closes.

### Step 7: Continue the Rebase

**This is different from a merge!** After resolving a rebase conflict, you do NOT commit. Instead, you tell git to continue the rebase:

**Option A -- Using the GoLand menu:**
Go to the top menu bar and click **Git > Continue Rebase**. This option only appears when a rebase is in progress.

**Option B -- Using the terminal:**
Press **Alt+F12** (Win/Linux) or **Option+F12** (macOS) to open the terminal, then run:
```bash
git add task/store.go
git rebase --continue
```

If there are more commits to replay, you might encounter additional conflicts. In this exercise, there is only one commit to replay, so the rebase should complete immediately.

### Step 8: Verify the Result

After the rebase completes:

1. Check the **bottom-right corner** of the IDE. The branch name should now show **`feature/filter-tasks`** (no longer detached HEAD or rebasing state).

2. Open the **Git** tool window by pressing **Alt+9** (Win/Linux) or **Cmd+9** (macOS), or go to **View > Tool Windows > Git**.

3. Click the **Log** tab. You should see a **linear history** -- your feature commit appears AFTER main's commit in a straight line, not as a separate branch with a merge commit. This is the key difference between rebase and merge: the history is clean and linear.

### If Something Goes Wrong

- **To close the merge tool without saving:** Click **Cancel** (bottom-right, next to Apply) or press **Escape**. The conflict remains unresolved and you can reopen it from **Git > Resolve Conflicts...**
- **To undo a change in the merge tool:** Press **Ctrl+Z** (Win/Linux) or **Cmd+Z** (macOS) while your cursor is in the center panel.
- **To abort the rebase entirely:** Go to **Git > Abort Rebase** from the top menu bar, or run `git rebase --abort` in the terminal (**Alt+F12** / **Option+F12**). This returns your branch to exactly the state it was in before the rebase started.
- **To start completely over:** Re-run the setup script:
  ```bash
  cd exercises/08-simple-rebase
  ./setup.sh
  ```

## Verification

```bash
# No conflict markers
grep -c "<<<<<<" task/store.go   # Should be 0

# Code compiles
go build ./...

# All methods present
grep "^func " task/store.go
# Should include: NewStore, Add, List, Search, FilterByPriority,
#                 FilterPending, FilterCompleted, Complete, Count, Delete

# Linear history (no merge commits)
git log --oneline --graph
# Should show a straight line, not a branch/merge pattern

# Current branch should be feature/filter-tasks
git branch --show-current
# Should output: feature/filter-tasks
```

## Deep Dive: Rebase vs Merge

### What Rebase Does

`git rebase main` (while on `feature`) does the following:

1. Finds the common ancestor of `feature` and `main`
2. Saves all commits unique to `feature` (your work)
3. Resets `feature` to point to the tip of `main`
4. Replays your saved commits one by one on top of `main`

Each replayed commit gets a **new hash** because its parent has changed. The content should be the same (after conflict resolution), but the commit identity is different.

```
BEFORE rebase:
          A---B---C  feature/filter-tasks
         /
    D---E---F  main

AFTER rebase:
              A'---B'---C'  feature/filter-tasks
             /
    D---E---F  main
```

### Why "Ours" and "Theirs" Swap

During replay step, git is essentially doing:

```
git checkout main           # main is now "ours"
git cherry-pick <your-commit>  # your commit is "theirs"
```

The cherry-pick applies your commit as a patch on top of the currently checked-out branch. At that moment, the checked-out branch (`main`) is "ours" and the incoming patch (your commit) is "theirs."

### When to Use Rebase vs Merge

**Use rebase** when:
- You want a clean, linear history
- You are updating a feature branch with the latest changes from `main`
- You have not pushed the branch yet (rebasing rewrites history)

**Use merge** when:
- You want to preserve the exact history of how branches diverged and came together
- The branch has already been pushed and others may be working on it
- You are integrating a completed feature into `main`

### The Golden Rule of Rebase

**Never rebase commits that have been pushed to a shared repository.** Rebase rewrites commit history (new hashes), so anyone who based their work on the old commits will have problems. Rebase is safe for local, unpublished commits.

### Aborting a Rebase

If things go wrong during a rebase, you can always abort:

```bash
git rebase --abort
```

Or in GoLand: **Git > Abort Rebase**

This returns your branch to exactly the state it was in before the rebase started.

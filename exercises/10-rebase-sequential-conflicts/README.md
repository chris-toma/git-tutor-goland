# Exercise 10: Rebase with Sequential Conflicts

## Concept

This exercise demonstrates what happens when a rebase produces a conflict at **every single commit replay**. You have 3 commits on your feature branch that each modify the same `Validate()` function, and the main branch also modified it. The rebase replays your 3 commits one at a time, and EACH one conflicts.

This is the most demanding rebase scenario. Each resolution affects the next conflict, so you must think ahead and maintain consistency across all three resolutions.

## Setup

```bash
cd exercises/10-rebase-sequential-conflicts
./setup.sh
```

Open `workspace/exercise-10` in GoLand.

The setup script has already started the rebase -- you are in the middle of replaying commit 1 of 3, and the first conflict is waiting for resolution.

## What Happened

1. **Initial commit**: `task/task.go` with a simple `Validate()` that only checks for empty title
2. **Main branch**: Enhanced `Validate()` to check minimum title length (3 chars) and positive ID
3. **Feature branch, Commit 1**: Added maximum title length (100 chars) and alpha-start check
4. **Feature branch, Commit 2**: Added priority range validation (builds on commit 1)
5. **Feature branch, Commit 3**: Replaced `fmt.Errorf` with custom `ValidationError` type (builds on commit 2)
6. **Rebase started**: `git rebase main` while on the feature branch

## Why Three Conflicts Occur

Rebase replays your commits one by one:

```
Replay 1:  main's Validate  +  your commit 1  =  CONFLICT
                                                    |
Replay 2:  resolved state   +  your commit 2  =  CONFLICT
                                                    |
Replay 3:  resolved state   +  your commit 3  =  CONFLICT
```

Each time, the base version is the result of the PREVIOUS resolution. So your resolution of conflict 1 directly affects what conflict 2 looks like.

## Shortcuts and UI Elements Used in This Exercise

| Action | Menu Path | Keyboard Shortcut |
|--------|-----------|-------------------|
| Resolve conflicts | **Git > Resolve Conflicts...** | — |
| Continue rebase | **Git > Continue Rebase** | — |
| Abort rebase | **Git > Abort Rebase** | — |
| Open Git tool window (Log tab) | **View > Tool Windows > Git** | **Alt+9** (Win/Linux) / **Cmd+9** (macOS) |
| Open Terminal | **View > Tool Windows > Terminal** | **Alt+F12** (Win/Linux) / **Option+F12** (macOS) |
| Apply non-conflicting changes | Magic wand icon in merge tool toolbar | — |
| Jump to next conflict | — | **F7** |
| Jump to previous conflict | — | **Shift+F7** |
| Undo in center panel | — | **Ctrl+Z** (Win/Linux) / **Cmd+Z** (macOS) |

## Resolution Flow

```
  GoLand (rebase in progress, conflict 1/3)
       │
       ▼
  ┌─ Round 1: your commit 1 replayed ──────────────────┐
  │  Git > Resolve Conflicts... → resolve task/task.go  │
  │  Combine main + your commit 1                       │
  │  [Apply] → Git > Continue Rebase                    │
  └─────────────────────────────────────────────────────┘
       │
       ▼
  ┌─ Round 2: your commit 2 replayed ──────────────────┐
  │  NEW conflict (base = Round 1's result)             │
  │  Resolve → add commit 2's methods                   │
  │  [Apply] → Git > Continue Rebase                    │
  └─────────────────────────────────────────────────────┘
       │
       ▼
  ┌─ Round 3: your commit 3 replayed ──────────────────┐
  │  NEW conflict (base = Round 2's result)             │
  │  Resolve → add commit 3's methods                   │
  │  [Apply] → Git > Continue Rebase                    │
  └─────────────────────────────────────────────────────┘
       │
       ▼
  Rebase complete → Log tab → verify linear history ✓
```

## Step-by-Step: Resolving All Three Conflicts

You will resolve three conflicts in sequence. After each resolution, you continue the rebase and immediately hit the next conflict. Stay focused -- each resolution builds on the previous one.

### Conflict 1 of 3: Title Max Length and Alpha-Start Check

**Context:** Main added min-length and ID checks. Your commit 1 added max-length and alpha-start check.

**Step 1a:** Go to the top menu bar and click **Git > Resolve Conflicts...** The Conflicts dialog appears with `task/task.go` listed. Double-click it (or click **Merge...**) to open the three-way merge tool.

**Step 1b:** Look at the panels. **Remember: during a rebase, ours and theirs are swapped!**

- **Left panel ("Yours")**: This is `main`'s version. You will see `Validate()` with a min-length check (`len(title) < 3`) and an ID check (`t.ID <= 0`). Even though it says "Yours," this is NOT your feature work.
- **Right panel ("Theirs")**: This is YOUR commit 1. You will see `Validate()` with a max-length check (`len(t.Title) > 100`) and a `startsWithAlpha()` check. Even though it says "Theirs," this IS your code.
- **Center panel ("Result")**: This starts partially filled.

**Step 1c:** Click the **"Apply Non-Conflicting Changes"** button (magic wand icon) in the toolbar.

**Step 1d:** Press **F7** to jump to each conflict region. For each one, you need to combine ALL checks from both sides. Click the **`>>`** arrow to accept the left side's check, then click the **`<<`** arrow to accept the right side's check. If a single region contains competing versions of the same function, click in the center panel and manually write a combined version.

The resolved `Validate()` should include checks for: empty title, min length (3), max length (100), starts with letter, and positive ID.

Also ensure:
- The `"unicode"` import from your commit is included (needed by `startsWithAlpha`)
- The `startsWithAlpha` function from your commit is included

**Step 1e:** Verify the status bar shows **"0 unresolved conflicts"**, then click **Apply**.

**Step 1f:** Continue the rebase. Go to **Git > Continue Rebase** from the top menu bar. Or open the terminal (**Alt+F12** / **Option+F12**) and run:
```bash
git add task/task.go
git rebase --continue
```

### Conflict 2 of 3: Priority Range Validation

The rebase immediately hits the second conflict. GoLand shows the Conflicts dialog again.

**Step 2a:** Double-click `task/task.go` in the Conflicts dialog to open the merge tool.

**Step 2b:** Look at the panels:

- **Left panel ("Yours")**: The result of YOUR conflict 1 resolution. You should see all the title checks plus the ID check. This is the current state of the rebased code.
- **Right panel ("Theirs")**: YOUR commit 2's changes. You will see `MinPriority`/`MaxPriority` constants and a priority range check added to `Validate()`.

**Step 2c:** Click the **"Apply Non-Conflicting Changes"** button (magic wand icon).

**Step 2d:** Press **F7** to jump to each conflict. Add the priority constants and the priority check to the existing validation. Click **`<<`** to accept the right side's additions where they are purely additive. For the `Validate()` function body, you may need to manually edit the center panel to insert the priority check among the existing checks.

After resolution, `Validate()` should now have: empty title, min length, max length, alpha-start, priority range, and ID check.

Also keep the `String()` update from your commit 2 that adds `(p%d)` priority display -- accept it with **`<<`** if it is in a conflict region.

**Step 2e:** Verify **"0 unresolved conflicts"**, then click **Apply**.

**Step 2f:** Continue the rebase: **Git > Continue Rebase** (or `git rebase --continue` in the terminal).

### Conflict 3 of 3: Custom ValidationError Type

The rebase hits the third and final conflict.

**Step 3a:** Double-click `task/task.go` in the Conflicts dialog to open the merge tool.

**Step 3b:** Look at the panels:

- **Left panel ("Yours")**: The result of YOUR conflict 2 resolution -- all checks using `fmt.Errorf`.
- **Right panel ("Theirs")**: YOUR commit 3's changes -- the `ValidationError` struct definition and all checks refactored to use `&ValidationError{...}` instead of `fmt.Errorf`.

**Step 3c:** Click the **"Apply Non-Conflicting Changes"** button (magic wand icon).

**Step 3d:** Press **F7** to jump to each conflict. This requires careful manual editing:

1. Accept the `ValidationError` struct definition from the right side (**`<<`**).
2. For the `Validate()` function body, you need to convert ALL checks to use `&ValidationError{...}`. The right side shows the pattern, but it may not have all the checks you added in conflicts 1 and 2. Click in the center panel and manually ensure every check (title empty, min length, max length, alpha-start, priority range, ID positive) uses `&ValidationError{...}` instead of `fmt.Errorf`.

**Step 3e:** Verify **"0 unresolved conflicts"**, then click **Apply**.

**Step 3f:** Continue the rebase: **Git > Continue Rebase** (or `git rebase --continue` in the terminal). This should be the final conflict -- the rebase completes.

Check the **bottom-right corner** of the IDE -- it should show your feature branch name (e.g., `feature/enhanced-validation`), no longer a detached HEAD state.

### If Something Goes Wrong

- **To close the merge tool without saving:** Click **Cancel** (bottom-right, next to Apply) or press **Escape**. The conflict remains unresolved and you can reopen it from **Git > Resolve Conflicts...**
- **To undo a change in the merge tool:** Press **Ctrl+Z** (Win/Linux) or **Cmd+Z** (macOS) while your cursor is in the center panel.
- **To abort the rebase entirely (at any point):** Go to **Git > Abort Rebase** from the top menu bar, or run `git rebase --abort` in the terminal (**Alt+F12** / **Option+F12**). This returns your branch to exactly the state it was in before the rebase started, discarding all resolutions.
- **To start completely over:** Re-run the setup script:
  ```bash
  cd exercises/10-rebase-sequential-conflicts
  ./setup.sh
  ```

## Understanding "Ours" vs "Theirs" Here

This is a **rebase**, so throughout ALL THREE conflicts:

- **Ours / Left** = The branch being rebased onto (initially `main`, then the result of previous resolutions)
- **Theirs / Right** = YOUR commit being replayed

This swap is consistent for every step of the rebase. "Ours" is always the current base state, and "theirs" is always the next commit being applied.

## Verification

```bash
# Rebase is complete (not in progress)
git status
# Should say "On branch feature/enhanced-validation", no rebase in progress

# No conflict markers
grep -c "<<<<<<" task/task.go   # Should be 0

# Code compiles
go build ./...

# All validation checks present:
grep "is required\|cannot be empty" task/task.go     # Title empty check
grep "at least 3\|min" task/task.go                   # Min length (from main)
grep "100 char" task/task.go                           # Max length (from commit 1)
grep "start with a letter" task/task.go                # Alpha start (from commit 1)
grep "MinPriority\|MaxPriority" task/task.go           # Priority range (from commit 2)
grep "positive\|must be" task/task.go                  # ID check (from main)
grep "ValidationError" task/task.go                    # Custom error type (from commit 3)

# Linear history with 4 commits (initial + main's + 3 rebased)
git log --oneline
# Should show 5 commits in a straight line

# Verify the rebase target is correct
git log --oneline main..HEAD
# Should show your 3 rebased commits
```

## Deep Dive: Why the Same Conflict Repeats

### The Cascade Effect

When you rebase 3 commits and each one touches the same code:

1. **Commit 1 replay**: Conflicts with main's changes. You resolve it by combining both.
2. **Commit 2 replay**: Your original commit 2 was based on commit 1's output. But now the base is different (it includes main's changes too). Git sees that commit 2's context does not match the current state, so it conflicts.
3. **Commit 3 replay**: Same pattern. Commit 3 was based on commit 2, but the base now includes main's changes plus your resolution adjustments.

### Each Resolution Affects the Next

This is the critical insight: when you resolve conflict 1, you are establishing the base for conflict 2. If you make a mistake in conflict 1 (e.g., accidentally drop main's ID check), then conflict 2's "ours" side will be missing that check, and you might not notice the omission.

**Strategy**: After each resolution, before continuing the rebase, review the entire Validate function to make sure it contains ALL the checks it should.

### Why Not Just Squash First?

You might wonder: "Why not squash the 3 feature commits into 1, then rebase?" That would give you only ONE conflict to resolve instead of three. And yes, that is often a valid strategy!

But this exercise exists to teach you the sequential conflict pattern, because:
- Sometimes you WANT to keep individual commits (e.g., each represents a separate logical change)
- Sometimes the commits are on a shared branch and you cannot squash them
- Understanding sequential conflicts makes you a much stronger git user

### Using `git rebase --abort`

If you get lost or make a mistake during a multi-step rebase, you can always abort:

```bash
git rebase --abort
```

This returns everything to the state before the rebase started. Then you can re-run the setup script and try again. In GoLand: **Git > Abort Rebase**.

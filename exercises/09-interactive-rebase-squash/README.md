# Exercise 09: Interactive Rebase -- Squash with Conflicts

## Concept

This exercise teaches **interactive rebase** -- specifically the **squash** operation. Interactive rebase lets you rewrite your commit history by combining (squashing), reordering, editing, or dropping commits. When you squash commits that modify the same lines, conflicts can arise.

Interactive rebase is essential for cleaning up messy commit histories before merging into main. Instead of 15 small "fix typo" and "WIP" commits, you create 2-3 clean, logical commits that tell a clear story.

### Interactive Rebase Actions

- **pick** -- Keep the commit as-is
- **squash** (or **s**) -- Combine this commit with the previous one, merging their commit messages
- **fixup** (or **f**) -- Like squash, but discard this commit's message (keep only the previous commit's message)
- **reword** (or **r**) -- Keep the commit but edit its message
- **drop** (or **d**) -- Delete the commit entirely
- **edit** (or **e**) -- Pause the rebase at this commit so you can amend it

## Setup

```bash
cd exercises/09-interactive-rebase-squash
./setup.sh
```

Open `workspace/exercise-09` in GoLand.

**Note**: Unlike previous exercises, this one does NOT start in a conflict state. You will trigger the conflict yourself.

## What Happened

The setup created a feature branch with 5 commits:

1. **"add priority constants and priority label display"** -- Adds priority constants and `PriorityLabel()`, updates `String()` to show `[HIGH]`
2. **"refine priority display with icons and lowercase labels"** -- Changes labels to lowercase (`"high"` not `"HIGH"`), adds `PriorityIcon()`, changes `String()` format again
3. **"add task validation and title trimming"** -- Adds `Validate()` method, `"strings"` import, title trimming in `NewTask()`
4. **"improve validation with custom error type and title check"** -- Replaces basic errors with `ValidationError` type, adds `startsWithLetter()`, adds `"unicode"` import
5. **"add completion timestamp and MarkDone method"** -- Adds `CompletedAt` field, `MarkDone()` method, `"time"` import, changes `String()` for completed tasks

### The Goal

Squash these 5 commits into 2:
1. **Commits 1 + 2** become: "add priority display with icons and labels"
2. **Commits 3 + 4 + 5** become: "add validation and completion tracking"

Conflicts will arise because commit 2 modifies lines that commit 1 introduced, and commit 4 modifies lines that commit 3 introduced.

## Shortcuts and UI Elements Used in This Exercise

| Action | Menu Path | Keyboard Shortcut |
|--------|-----------|-------------------|
| Open Git tool window (Log tab) | **View > Tool Windows > Git** | **Alt+9** (Win/Linux) / **Cmd+9** (macOS) |
| Start interactive rebase | Right-click commit in Log > **Interactively Rebase from Here...** | — |
| Start rebase from menu | **Git > Rebase...** (check "Interactive") | — |
| Continue rebase | **Git > Continue Rebase** | — |
| Abort rebase | **Git > Abort Rebase** | — |
| Resolve conflicts | **Git > Resolve Conflicts...** | — |
| Open Terminal | **View > Tool Windows > Terminal** | **Alt+F12** (Win/Linux) / **Option+F12** (macOS) |
| Apply non-conflicting changes | Magic wand icon in merge tool toolbar | — |
| Jump to next conflict | — | **F7** |
| Undo in center panel | — | **Ctrl+Z** (Win/Linux) / **Cmd+Z** (macOS) |

## Resolution Flow

```
  GoLand → Alt+9/Cmd+9 → Log tab
       │
       ▼
  Right-click initial commit → "Interactively Rebase from Here..."
       │
       ▼
  Set actions: pick, squash, pick, squash, squash
       │
       ▼
  [Start Rebasing]
       │
       ▼
  ┌─ Squash 2→1: Conflict! ────────────────────┐
  │  Git > Resolve Conflicts...                 │
  │  Resolve → [Apply] → Git > Continue Rebase  │
  │  Edit combined commit message               │
  └─────────────────────────────────────────────┘
       │
       ▼
  ┌─ Squash 4→3: Conflict! ────────────────────┐
  │  Same process: Resolve → Apply → Continue   │
  └─────────────────────────────────────────────┘
       │
       ▼
  ┌─ Squash 5→(3+4): may conflict ─────────────┐
  │  Resolve if needed → Apply → Continue       │
  │  Edit combined commit message               │
  └─────────────────────────────────────────────┘
       │
       ▼
  Log tab → verify 2 commits (down from 5) ✓
```

## Step-by-Step: Interactive Rebase in GoLand

### Step 1: Open the Git Log

Press **Alt+9** (Win/Linux) or **Cmd+9** (macOS) to open the **Git** tool window at the bottom of the IDE. You can also reach it via **View > Tool Windows > Git**.

Click the **Log** tab. You should see the 5 feature commits listed in reverse chronological order (newest at top), plus the initial commit from main. Each commit shows its message, author, and date.

### Step 2: Start Interactive Rebase

**Option A -- From the Git Log (recommended):**

1. In the Log tab, scroll down and find the initial commit with message **"initial commit: basic task struct"**.
2. Right-click on that commit. A context menu appears.
3. Click **Interactively Rebase from Here...**

**Option B -- From the Git menu:**

1. Go to the top menu bar and click **Git > Rebase...**
2. A dialog appears. Check the **"Interactive"** checkbox.
3. In the "Onto" field, select the base commit (the initial commit or `main`).
4. Click **Rebase**.

### Step 3: Configure the Rebase Actions

GoLand opens an **interactive rebase dialog** in the center of the screen. It shows all 5 commits listed top-to-bottom (oldest at top). Each commit has a **dropdown** on the left side showing its action (defaulting to **pick**).

Click the dropdown next to each commit to change its action. Set them up as follows:

| Commit | Action (select from dropdown) |
|--------|-------------------------------|
| 1. "add priority constants and priority label display" | **pick** (leave as default) |
| 2. "refine priority display with icons and lowercase labels" | **squash** |
| 3. "add task validation and title trimming" | **pick** (leave as default) |
| 4. "improve validation with custom error type and title check" | **squash** |
| 5. "add completion timestamp and MarkDone method" | **squash** |

The **squash** action merges a commit into the one above it in the list. So commit 2 squashes into commit 1, and commits 4 and 5 squash into commit 3.

You can also drag and drop commits to reorder them, but that is not needed for this exercise.

Find the **Start Rebasing** button at the bottom of the dialog and click it. The rebase begins.

### Step 4: Resolve the First Conflict (Squash 2 into 1)

When commit 2 is squashed into commit 1, git tries to combine their changes. Since commit 2 modified the same `PriorityLabel()` function and `String()` method that commit 1 introduced, a conflict occurs.

GoLand automatically opens the **Conflicts** dialog showing `task/task.go`. Double-click it (or click **Merge...**) to open the three-way merge tool.

**Remember the ours/theirs swap during rebase:**

- **Left panel ("Yours")**: The result of commit 1 -- priority labels with `"HIGH"`, `"MEDIUM"`, `"LOW"`. This is labeled "Yours" because during rebase, the already-applied commit is "ours."
- **Right panel ("Theirs")**: Commit 2's changes -- lowercase labels (`"high"`, `"medium"`, `"low"`), `PriorityIcon()` function, and a new `String()` format. This is your later refinement, labeled "Theirs."

**Resolution:** Since commit 2 is the final refinement of the priority display, you want the right side's version. Click the **`<<`** arrows for each conflict region to accept the right side. Or use **F7** to navigate to each conflict and click **`<<`** for each one.

Click the **"Apply Non-Conflicting Changes"** button (magic wand icon) if any green regions remain, then verify the status bar shows **"0 unresolved conflicts"**.

Click **Apply** to save the resolution.

Now continue the rebase:

**Option A -- GoLand menu:** Go to the top menu bar and click **Git > Continue Rebase**.

**Option B -- Terminal:** Press **Alt+F12** / **Option+F12** and run:
```bash
git add task/task.go
git rebase --continue
```

GoLand opens a **commit message editor** showing the combined messages from commits 1 and 2. Edit it to read: **"add priority display with icons and labels"**. Click **OK** or save and close the editor.

### Step 5: Resolve the Second Conflict (Squash 4 into 3)

When commit 4 is squashed into commit 3, the same pattern repeats. Commit 4 changed the `Validate()` function that commit 3 introduced.

The Conflicts dialog appears again. Double-click `task/task.go` to open the merge tool.

- **Left panel ("Yours")**: Commit 3's validation -- basic `fmt.Errorf` errors, `Validate()` function with simple checks.
- **Right panel ("Theirs")**: Commit 4's validation -- `ValidationError` custom type, `startsWithLetter()` helper, refined error handling.

**Resolution:** Click **`<<`** for each conflict region to accept the right side (commit 4 is the refinement). Click **"Apply Non-Conflicting Changes"** (magic wand icon) for any remaining green regions.

Click **Apply**, then continue the rebase: **Git > Continue Rebase** (or `git rebase --continue` in the terminal).

Edit the commit message to: **"add validation and completion tracking"** (this will be further combined with commit 5 next).

### Step 6: Handle the Third Squash (5 into 3+4)

Commit 5 may or may not conflict when squashed. If a conflict occurs, the Conflicts dialog appears again. Open the merge tool for `task/task.go`.

The conflict will likely be in the import block (adding `"time"`) and possibly the struct definition (adding `CompletedAt`). Accept commit 5's additions: click **`<<`** for each region that adds the new content. Click **"Apply Non-Conflicting Changes"** (magic wand icon) for any green regions.

Click **Apply**, then continue: **Git > Continue Rebase**.

If a commit message editor appears, set it to: **"add validation and completion tracking"**. Click **OK**.

### Step 7: Verify the Result

After the rebase completes, check the Git log:

1. Press **Alt+9** (Win/Linux) or **Cmd+9** (macOS) to open the **Git** tool window.
2. Click the **Log** tab.
3. You should see exactly **3 commits** total: the initial commit from main, plus your 2 squashed commits. The history is a straight line with no branches.

Check the bottom-right corner of the IDE -- the branch name should show your feature branch (not a detached HEAD state).

### If Something Goes Wrong

- **To close the merge tool without saving:** Click **Cancel** (bottom-right, next to Apply) or press **Escape**. The conflict remains unresolved.
- **To undo a change in the merge tool:** Press **Ctrl+Z** (Win/Linux) or **Cmd+Z** (macOS) while your cursor is in the center panel.
- **To abort the rebase entirely:** Go to **Git > Abort Rebase** from the top menu bar, or run `git rebase --abort` in the terminal (**Alt+F12** / **Option+F12**). This returns your branch to exactly the state it was in before the rebase started (all 5 original commits intact).
- **To restore after a completed rebase went wrong:** Run `git reset --hard ORIG_HEAD` in the terminal. This restores your branch to the pre-rebase state.
- **To start completely over:** Re-run the setup script:
  ```bash
  cd exercises/09-interactive-rebase-squash
  ./setup.sh
  ```

## Verification

```bash
# Check commit count (should be 3: initial + 2 squashed)
git log --oneline | wc -l   # Should be 3

# Check commit messages
git log --oneline
# Should show:
#   <hash> add validation and completion tracking
#   <hash> add priority display with icons and labels
#   <hash> initial commit: basic task struct

# Code compiles
go build ./...

# All features present
grep "PriorityIcon" task/task.go     # From commits 1+2
grep "ValidationError" task/task.go  # From commits 3+4
grep "CompletedAt" task/task.go      # From commit 5

# No conflict markers
grep -c "<<<<<<" task/task.go   # Should be 0
```

## Deep Dive: Interactive Rebase

### Why Squash Causes Conflicts

When you squash commit B into commit A:

1. Git starts with the state BEFORE commit A
2. Applies commit A's changes
3. Tries to apply commit B's changes on top

If commit B modified lines that commit A introduced (which it often does, since B is a refinement of A), those lines do not exist in the pre-A state. Git sees commit A adding the lines and commit B modifying them -- when combined, there is ambiguity about the final state.

### Squash vs Fixup

- **Squash**: Combines commits AND their messages. You get to edit the combined message.
- **Fixup**: Combines commits but DISCARDS the later commit's message. Use this for "fix typo" or "oops" commits where the message is not valuable.

### When to Use Interactive Rebase

- **Before opening a pull request**: Clean up your commit history into logical, reviewable chunks
- **After code review**: Squash "address review feedback" commits into the original commits
- **To reorder commits**: Put related changes together
- **To drop commits**: Remove accidental commits or debug code

### Safety: ORIG_HEAD and Reflog

Before starting an interactive rebase, git saves your current position in **ORIG_HEAD**. If the rebase goes wrong:

```bash
git reset --hard ORIG_HEAD
```

This restores your branch to exactly where it was. You can also find any "lost" commits in the reflog:

```bash
git reflog
```

The reflog records every HEAD movement, so even after rewriting history, the old commits are still recoverable (for at least 30 days by default).

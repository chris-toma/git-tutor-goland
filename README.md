# Git Conflict Resolution & Rebasing Tutorial for GoLand

A hands-on tutorial project for learning git conflict resolution and rebasing using the **GoLand IDE**. The example code is a functional Go CLI application (a task manager) that you will work with across 12 progressively challenging exercises.

## What This Project Is

This tutorial teaches you how to resolve merge conflicts and perform rebasing operations using GoLand's built-in Git integration. Rather than working with artificial examples, every exercise uses realistic Go code from a task manager CLI application. You will encounter the same kinds of conflicts that arise in real-world collaborative development.

Each exercise includes:
- An automated setup script that creates a self-contained git repository in a conflict state
- A detailed README with GoLand-specific instructions
- A verification section so you can confirm your resolution is correct
- A deep dive explaining the underlying git concepts

## Prerequisites

Before starting, make sure you have the following installed:

- **Git** (version 2.20 or later) -- the distributed version control system
- **Go** (version 1.21 or later) -- the Go programming language compiler and tools
- **GoLand** (version 2023.2 or later) -- JetBrains' IDE for Go development

Verify your installations:

```bash
git --version
go version
```

## How GoLand's Git Integration Works

GoLand has deep integration with Git. Here is a quick overview of the tools you will use throughout this tutorial:

### The Git Menu (Main Menu > Git)

This is your primary entry point for git operations:

- **Git > Commit...** (Cmd+K / Ctrl+K) -- stage and commit changes
- **Git > Push...** (Cmd+Shift+K / Ctrl+Shift+K) -- push commits to a remote
- **Git > Pull...** -- fetch and integrate remote changes
- **Git > Merge...** -- merge one branch into another
- **Git > Rebase...** -- rebase the current branch onto another
- **Git > Branches...** -- view, create, switch, and delete branches

### The Git Tool Window

Open it via **View > Tool Windows > Git** (or click the "Git" tab at the bottom of the IDE). This window has several tabs:

- **Log** tab -- a visual graph of your commit history, showing branches, merges, and HEAD position. You can right-click commits here to cherry-pick, rebase, reset, and more.
- **Console** tab -- shows the raw git commands GoLand runs behind the scenes.
- **Stash** tab -- manage stashed changes.

### The Three-Way Merge Tool

When you encounter a conflict, GoLand opens a three-panel merge dialog:

```
+------------------+------------------+------------------+
|   Left Panel     |  Center Panel    |  Right Panel     |
|   (Yours/Local)  |  (Result)        |  (Theirs/Remote) |
|                  |                  |                  |
|  Your changes    |  Final merged    |  Their changes   |
|  from the        |  output that     |  from the        |
|  current branch  |  will be saved   |  incoming branch |
+------------------+------------------+------------------+
```

- **Left panel (Yours)**: Shows your local version -- the branch you are currently on.
- **Right panel (Theirs)**: Shows the incoming version -- the branch being merged in.
- **Center panel (Result)**: The final merged file that will be written to disk. This is what you edit.

```
┌─────────────────────────────────────────────────────────────────────────┐
│  Merge Tool Toolbar: [Apply Non-Conflicting ✨] [Prev ◄] [Next ►]     │
├─────────────────────┬───────────────────────┬───────────────────────────┤
│                     │                       │                           │
│   LEFT PANEL        │   CENTER PANEL        │   RIGHT PANEL             │
│   "Yours" (Local)   │   "Result" (Output)   │   "Theirs" (Remote)       │
│                     │                       │                           │
│   ┌─────────────┐   │   ┌─────────────┐     │   ┌─────────────┐        │
│   │ Your code   │ >> │   │ Final code  │  << │   │ Their code  │        │
│   │ from the    │───►│   │ that gets   │◄────│   │ from the    │        │
│   │ current     │   │   │ saved to    │     │   │ incoming    │        │
│   │ branch      │   │   │ disk        │     │   │ branch      │        │
│   └─────────────┘   │   └─────────────┘     │   └─────────────┘        │
│                     │                       │                           │
│  >> = Accept Left   │   You can type        │   << = Accept Right       │
│  X  = Ignore        │   directly here!      │   X  = Ignore             │
│                     │                       │                           │
│  GREEN = non-       │                       │   GREEN = non-            │
│    conflicting      │                       │     conflicting           │
│  RED = conflict     │                       │   RED = conflict          │
│                     │                       │                           │
├─────────────────────┴───────────────────────┴───────────────────────────┤
│  Status: 2 of 5 differences  |  1 unresolved conflict  |  [Apply] [Cancel] │
└─────────────────────────────────────────────────────────────────────────┘
```

Key buttons in the merge tool:
- **Accept Left** (green arrow pointing right from left panel): Apply a change from your side
- **Accept Right** (green arrow pointing left from right panel): Apply a change from their side
- **Accept Both**: Include changes from both sides (order may matter)
- **Apply Non-Conflicting Changes**: Automatically accept all changes that do not conflict
- **F7 / Shift+F7**: Navigate to the next / previous conflict

### Conflict Detection

When you open a project that has unresolved merge conflicts (e.g., after running a setup script), GoLand automatically detects them and shows a notification. You can also see conflicted files marked with a red icon in the Project tool window.

## Key Git Concepts

These concepts come up repeatedly throughout the exercises. Read through them now and refer back as needed.

### HEAD

**HEAD** is a pointer to the current commit you are working on. It usually points to a branch name (e.g., `HEAD -> main`), which in turn points to the latest commit on that branch. When you checkout a commit directly (not a branch), you enter "detached HEAD" state.

### Index / Staging Area

The **index** (also called the **staging area**) is a buffer between your working directory and the repository. When you `git add` a file, you copy it from the working tree into the index. When you `git commit`, the index is what gets committed. After resolving conflicts, you must stage the resolved files before committing.

### Working Tree

The **working tree** (or working directory) is the actual files on disk. This is where you edit files. It may contain changes that are not yet staged or committed.

### Merge vs Rebase

Both integrate changes from one branch into another, but they do it differently:

- **Merge**: Creates a new "merge commit" that has two parents, preserving the full history of both branches. The branch histories remain intact.
- **Rebase**: Replays your commits on top of another branch, rewriting history to create a linear sequence. The commits get new hashes because their parent changes.

**When to use merge**: When you want to preserve the exact history of how branches diverged and came back together. Good for integrating long-lived feature branches.

**When to use rebase**: When you want a clean, linear history. Good for keeping a feature branch up-to-date with main before merging.

### Conflict Markers

When git cannot automatically merge changes, it inserts conflict markers into the file:

```
<<<<<<< HEAD
Your version of the code (current branch)
=======
Their version of the code (incoming branch)
>>>>>>> feature-branch
```

- Everything between `<<<<<<< HEAD` and `=======` is from "ours" (current branch)
- Everything between `=======` and `>>>>>>>` is from "theirs" (incoming branch)
- The `=======` line separates the two versions

### Ours vs Theirs (and How They Flip During Rebase)

This is one of the most confusing aspects of git:

**During a merge** (`git merge feature-branch`):
- **Ours** = the branch you are ON (e.g., `main`)
- **Theirs** = the branch being merged IN (e.g., `feature-branch`)

**During a rebase** (`git rebase main` while on `feature-branch`):
- **Ours** = the branch you are rebasing ONTO (`main`) -- this is COUNTERINTUITIVE
- **Theirs** = YOUR commits being replayed (`feature-branch`)

The reason for this flip: during rebase, git checks out the target branch first, then replays your commits one by one. From git's perspective at each replay step, the target branch is "ours" (it is checked out) and the commit being applied is "theirs."

### Fast-Forward

A **fast-forward** merge happens when the target branch has not diverged -- it simply moves the branch pointer forward. No merge commit is created because there is nothing to merge. Example: if `main` has not changed since you branched off, merging your branch back into `main` is a fast-forward.

### Three-Way Merge

A **three-way merge** uses three versions of a file to determine the correct merge result:

1. **Base** (the merge base) -- the common ancestor of both branches
2. **Ours** -- our version
3. **Theirs** -- their version

By comparing each side to the base, git can determine what changed on each side and whether those changes conflict.

### Merge Base

The **merge base** is the most recent common ancestor commit of two branches. Git finds it automatically using `git merge-base branch-a branch-b`. The merge base is critical because it tells git what the file looked like BEFORE either side made changes.

### ORIG_HEAD

**ORIG_HEAD** is a reference that git sets before "dangerous" operations like merge, rebase, or reset. It points to where HEAD was before the operation started. Useful for undoing: `git reset --hard ORIG_HEAD` will undo a merge.

### MERGE_HEAD

**MERGE_HEAD** exists only during a merge and points to the commit being merged in. It is removed after you complete or abort the merge.

### Reflog

The **reflog** (reference log) records every change to HEAD and branch tips in your local repository. Even if you "lose" commits through a bad rebase or reset, they are almost always recoverable via `git reflog`. View it with `git reflog` or in GoLand's Git Log with "Show All Branches."

## Workflow Diagrams

### Merge Conflict Resolution Flow (GoLand)

```
  Run setup.sh → Open workspace in GoLand (File > Open...)
       │
       ▼
  GoLand shows notification: "Merge conflicts detected"
       │
       ▼
  Git > Resolve Conflicts...
       │
       ▼
  ┌─────────────────────────────────────────┐
  │  Conflicts dialog shows file list       │
  │  Double-click a file (or click Merge)   │
  └─────────────────────────────────────────┘
       │
       ▼
  Three-way merge tool opens
       │
       ▼
  Click ✨ "Apply Non-Conflicting Changes" (magic wand)
       │
       ▼
  For each RED conflict region:
       │
       ├── Accept Left?  → Click >> arrow
       ├── Accept Right? → Click << arrow
       ├── Accept Both?  → Click >> then <<
       └── Custom?       → Type in center panel
       │
       ▼
  Press F7 to jump to next conflict → repeat
       │
       ▼
  Status bar shows "0 unresolved conflicts"
       │
       ▼
  Click [Apply] button
       │
       ▼
  More conflicted files? → Double-click next file, repeat
       │
       no
       │
       ▼
  Ctrl+K / Cmd+K → Commit dialog → [Commit] → Done ✓
```

### Rebase Conflict Resolution Flow (GoLand)

```
  Run setup.sh → Open workspace in GoLand
       │
       ▼
  Bottom-right shows "Rebasing..." or "HEAD detached"
       │
       ▼
  ┌───────────────────────────────────────────────┐
  │  REMEMBER: During rebase the panels SWAP:     │
  │  Left  ("Yours")  = branch rebasing ONTO      │
  │  Right ("Theirs") = YOUR commits (replayed)   │
  │                                               │
  │  Your code is on the RIGHT, not the left!     │
  └───────────────────────────────────────────────┘
       │
       ▼
  Git > Resolve Conflicts... → Three-way merge tool
       │
       ▼
  Resolve all conflicts (same as merge flow)
       │
       ▼
  Click [Apply]
       │
       ▼
  Git > Continue Rebase    ← NOT "Commit"!
       │
       ▼
  More commits to replay? ──yes── Another conflict
       │                          Git > Resolve Conflicts...
       no                         Repeat
       │
       ▼
  Rebase complete → Alt+9/Cmd+9 → Log tab → verify linear history ✓
```

### Interactive Rebase (Squash) Flow (GoLand)

```
  Open Git Log tab (Alt+9 / Cmd+9 → Log)
       │
       ▼
  Right-click base commit → "Interactively Rebase from Here..."
       │
       ▼
  ┌────────────────────────────────────────────┐
  │  Interactive Rebase dialog:                │
  │  Commit 1: [pick  ▼]  "add feature"       │
  │  Commit 2: [squash▼]  "refine feature"    │
  │  Commit 3: [pick  ▼]  "add validation"    │
  │  Commit 4: [squash▼]  "improve validation"│
  │  Commit 5: [squash▼]  "add completion"    │
  │                                            │
  │  [Start Rebasing]                          │
  └────────────────────────────────────────────┘
       │
       ▼
  Conflict during squash!
       │
       ▼
  Git > Resolve Conflicts... → resolve → [Apply]
       │
       ▼
  Git > Continue Rebase → edit commit message → confirm
       │
       ▼
  More conflicts? → resolve → continue → repeat
       │
       ▼
  All squashes done → Log tab → verify fewer commits ✓
```

### Cherry-Pick Flow (GoLand)

```
  Open Git Log (Alt+9 / Cmd+9 → Log tab)
       │
       ▼
  Switch to "All Branches" view (dropdown at top)
       │
       ▼
  Find the commit on the source branch
       │
       ▼
  Right-click commit → "Cherry-Pick"
       │
       ├── No conflict → Cherry-pick complete ✓
       │
       └── Conflict!
            │
            ▼
       Git > Resolve Conflicts... → resolve → [Apply]
            │
            ▼
       git add → git commit (or Ctrl+K / Cmd+K)
            │
            ▼
       Cherry-pick complete ✓
```

## How to Use the Exercises

Each exercise follows the same workflow:

1. **Open a terminal** and navigate to the exercise directory
2. **Run the setup script**:
   ```bash
   cd exercises/01-simple-line-conflict
   ./setup.sh
   ```
3. **Open the workspace directory** in GoLand:
   - The script will tell you exactly which directory to open
   - In GoLand: **File > Open...** and select the workspace directory
4. **Follow the exercise README** for step-by-step instructions
5. **Verify your resolution** using the verification section in the README

Each setup script creates an isolated git repository in the `workspace/` directory at the project root. The `workspace/` directory is gitignored, so it will not interfere with the tutorial project itself.

To reset an exercise, simply run its setup script again -- it will delete and recreate the workspace.

## Table of Contents

| #  | Exercise | Concept | Difficulty |
|----|----------|---------|------------|
| 01 | [Simple Line Conflict](exercises/01-simple-line-conflict/README.md) | Basic merge conflict on single lines | Beginner |
| 02 | [Function Body Conflict](exercises/02-function-body-conflict/README.md) | Conflicting rewrites of an entire function | Beginner |
| 03 | [Struct Definition Conflict](exercises/03-struct-definition-conflict/README.md) | Both branches add fields to the same struct | Beginner |
| 04 | [Import Block Conflict](exercises/04-import-block-conflict/README.md) | Conflicting import blocks and GoLand's optimize imports | Intermediate |
| 05 | [Delete vs Modify](exercises/05-delete-vs-modify/README.md) | One branch deletes code, the other modifies it | Intermediate |
| 06 | [Multiple Hunks in One File](exercises/06-multiple-hunks/README.md) | Three separate conflicts in a single file | Intermediate |
| 07 | [Multi-File Conflict](exercises/07-multi-file-conflict/README.md) | Conflicts across three files that must be resolved consistently | Intermediate |
| 08 | [Simple Rebase Conflict](exercises/08-simple-rebase/README.md) | Your first rebase conflict (ours/theirs flip!) | Intermediate |
| 09 | [Interactive Rebase -- Squash with Conflicts](exercises/09-interactive-rebase-squash/README.md) | Squashing commits that modify the same lines | Advanced |
| 10 | [Rebase with Sequential Conflicts](exercises/10-rebase-sequential-conflicts/README.md) | Resolving the same conflict three times in a row | Advanced |
| 11 | [Cherry-Pick Conflict](exercises/11-cherry-pick-conflict/README.md) | Cherry-picking a commit that depends on prior context | Advanced |
| 12 | [Three-Way Merge -- Understanding the Base](exercises/12-three-way-merge-base/README.md) | Using the merge base to make informed resolution decisions | Advanced |

## Tips for Using GoLand's Three-Way Merge Tool

1. **Always click "Apply Non-Conflicting Changes" first.** This resolves all the easy parts automatically, letting you focus only on the actual conflicts.

2. **Use F7 and Shift+F7 to navigate.** These shortcuts jump between conflict regions so you do not miss any.

3. **Read all three panels.** The left and right panels show what each side changed. The center panel shows the result. Understanding the intent of each change helps you make the right decision.

4. **You can type in the center panel.** You are not limited to "Accept Left" or "Accept Right." Sometimes the correct resolution is a combination that requires manual editing.

5. **Use "Accept Both" carefully.** It inserts both versions sequentially, which is often correct for additive changes (like adding new fields to a struct) but wrong when the changes are alternative implementations.

6. **Check the git diff after resolving.** Use `git diff --cached` in the terminal or GoLand's diff view to review what you are about to commit.

7. **Do not panic.** You can always re-run the setup script to start over. You can also use `git merge --abort` or `git rebase --abort` to cancel an in-progress operation.

8. **Pay attention to "ours" vs "theirs" during rebase.** They are swapped compared to merge. The exercises will remind you each time, but this is the most common source of confusion.

## Resetting an Exercise

To start an exercise over from scratch, simply run its setup script again:

```bash
./exercises/01-simple-line-conflict/setup.sh
```

The script will remove the previous workspace and create a fresh one.

## License

This tutorial is provided for educational purposes. Feel free to use, modify, and share it.

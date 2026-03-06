# Exercise 01: Simple Line Conflict

## Concept

This exercise introduces the most basic type of merge conflict: two branches modify the **same lines** in the same file with different values. Git cannot decide which version to keep, so it marks the conflict and asks you to resolve it.

This is the bread and butter of conflict resolution. You will encounter this pattern constantly in collaborative development -- two developers change the same constant, the same configuration value, or the same line of logic.

## Setup

Run the setup script from a terminal:

```bash
cd exercises/01-simple-line-conflict
./setup.sh
```

Then open the workspace directory in GoLand: **File > Open...** and select the `workspace/exercise-01` directory.

## What Happened

The setup script created this scenario:

1. **Initial commit**: `main.go` with `AppVersion = "1.0.0"` and `AppName = "TaskManager"`
2. **Branch `feature/update-branding`**: Changed version to `"2.0.0"` and name to `"TaskManager Pro"`
3. **Branch `feature/update-version`**: Changed version to `"1.5.0"` and name to `"TaskManager Plus"`
4. **Merge attempt**: While on `feature/update-branding`, attempted to merge `feature/update-version`

Both branches changed the same two lines (`AppVersion` and `AppName`), so git cannot automatically merge them.

## What the Conflict Looks Like

If you open `main.go` in a text editor, you will see conflict markers:

```go
<<<<<<< HEAD
const AppVersion = "2.0.0"
const AppName = "TaskManager Pro"
=======
const AppVersion = "1.5.0"
const AppName = "TaskManager Plus"
>>>>>>> feature/update-version
```

- **`<<<<<<< HEAD`** marks the start of YOUR version (the branch you are on: `feature/update-branding`)
- **`=======`** separates the two versions
- **`>>>>>>> feature/update-version`** marks the end of THEIR version (the branch being merged in)

## Shortcuts and UI Elements Used in This Exercise

| Action | Menu Path | Keyboard Shortcut |
|--------|-----------|-------------------|
| Open Git tool window | **View > Tool Windows > Git** | **Alt+9** (Win/Linux) / **Cmd+9** (macOS) |
| Open Terminal | **View > Tool Windows > Terminal** | **Alt+F12** (Win/Linux) / **Option+F12** (macOS) |
| Resolve conflicts | **Git > Resolve Conflicts...** | — |
| Commit changes | **Git > Commit...** | **Ctrl+K** (Win/Linux) / **Cmd+K** (macOS) |
| Apply non-conflicting changes | Magic wand icon in merge tool toolbar | — |
| Jump to next difference | — | **F7** |
| Jump to previous difference | — | **Shift+F7** |

## Resolution Flow

```
  GoLand → Git > Resolve Conflicts... → double-click main.go
       │
       ▼
  Three-way merge tool opens
       │
       ▼
  Click ✨ (Apply Non-Conflicting Changes)
       │
       ▼
  One conflict region (red) → click >> to Accept Left
       │                      OR click << to Accept Right
       ▼
  Click [Apply] → Ctrl+K/Cmd+K → [Commit] → Done ✓
```

## Step-by-Step: Resolving in GoLand

### Step 1: Observe the Conflict

When you open the project in GoLand, look at the top of the editor area. You will see a notification banner that says something like **"Merge conflicts detected"** with a **Resolve** link. In the **Project** tool window on the left side, `main.go` will appear with a red file icon indicating it has unresolved conflicts.

If the notification has disappeared, that is fine -- you will open the conflict dialog manually in the next step.

### Step 2: Open the Merge Dialog

Go to the top menu bar and click **Git > Resolve Conflicts...**

A dialog window titled **"Conflicts"** (or **"Merge Conflicts"**) appears in the center of the screen. It shows a list of files with conflicts. In this exercise, you will see one file listed:

- `main.go` -- with a label like **"Modified in both"**

On the right side of the dialog, you will see buttons: **Accept Yours**, **Accept Theirs**, and **Merge...**

### Step 3: Open the Three-Way Merge Tool

Double-click `main.go` in the conflict list. Alternatively, select it and click the **Merge...** button on the right side of the dialog.

GoLand opens its **three-way merge tool**, which fills the editor area with three side-by-side panels:

- **Left panel** -- labeled **"Yours"** at the top. This shows your version from `feature/update-branding`: `AppVersion = "2.0.0"` and `AppName = "TaskManager Pro"`.
- **Right panel** -- labeled **"Theirs"** at the top. This shows the incoming version from `feature/update-version`: `AppVersion = "1.5.0"` and `AppName = "TaskManager Plus"`.
- **Center panel** -- labeled **"Result"** at the top. This is the final merged output that will be saved to disk. It starts partially filled with the content both sides agree on.

Between the left panel and center panel, you will see **`>>`** arrow buttons next to each changed region. Between the right panel and center panel, you will see **`<<`** arrow buttons. Each change region is also marked with an **`X`** button to ignore that change.

Conflicting regions are highlighted in **red**. Non-conflicting changes from one side are highlighted in **green**. Non-conflicting changes that are identical on both sides are highlighted in **blue**.

### Step 4: Apply Non-Conflicting Changes

Look at the **toolbar at the top of the merge tool**. Find the **"Apply Non-Conflicting Changes"** button -- it looks like a magic wand icon. Click it.

This automatically resolves any parts of the file where only one side made changes (green-highlighted regions). In this exercise, most of the file is identical on both sides, so the green regions will be filled into the center panel automatically. The red (conflicting) regions remain unresolved.

After clicking, check the status bar at the bottom of the merge tool. It will show something like **"2 unresolved conflicts"** (the `AppVersion` and `AppName` lines).

### Step 5: Resolve the Conflict

The remaining red-highlighted region contains the two conflicting lines (`AppVersion` and `AppName`). You have three options:

**Option A -- Accept Left (your version):** Click the **`>>`** arrow button in the gutter between the left panel and the center panel, next to the red-highlighted region. This copies `AppVersion = "2.0.0"` and `AppName = "TaskManager Pro"` into the center panel.

**Option B -- Accept Right (their version):** Click the **`<<`** arrow button in the gutter between the right panel and the center panel. This copies `AppVersion = "1.5.0"` and `AppName = "TaskManager Plus"` into the center panel.

**Option C -- Edit manually:** Click directly in the center panel where the conflict region is. A text cursor appears. Type your own values -- for example, `AppVersion = "2.0.0"` with `AppName = "TaskManager Plus"`.

For this exercise, try **Option A** -- click the **`>>`** arrow to accept the left side. After clicking, the red highlighting disappears and the center panel shows the accepted values. The status bar at the bottom should now show **"0 unresolved conflicts"**.

### Step 6: Save and Close

Look at the bottom-right corner of the merge tool. Click the **Apply** button. GoLand saves the merged result to `main.go` on disk and marks the file as resolved. The merge tool closes and you return to the normal editor view.

If you open `main.go` now, you will see a clean file with no conflict markers -- just your chosen values.

### Step 7: Complete the Merge

You need to commit the merge. There are two ways:

**Option A -- Using the commit dialog:**

1. Press **Ctrl+K** (Win/Linux) or **Cmd+K** (macOS), or go to **Git > Commit...** from the top menu bar.
2. The **Commit** dialog opens on the left side of the IDE. You will see `main.go` listed under **Changes** with a checkbox next to it (it should already be checked).
3. In the **Commit Message** text area at the bottom, GoLand has pre-filled a merge commit message like `Merge branch 'feature/update-version' into feature/update-branding`. You can keep this or edit it.
4. Click the **Commit** button at the bottom of the dialog.

**Option B -- Using the terminal:**

1. Press **Alt+F12** (Win/Linux) or **Option+F12** (macOS) to open the Terminal panel at the bottom of the IDE.
2. Run the following commands:
   ```bash
   git add main.go
   git commit -m "merge feature/update-version into feature/update-branding"
   ```

### If Something Goes Wrong

- **To close the merge tool without saving:** Click the **Cancel** button (bottom-right of the merge tool, next to Apply) or press **Escape**. The conflict remains unresolved and you can try again.
- **To undo a change in the merge tool:** Press **Ctrl+Z** (Win/Linux) or **Cmd+Z** (macOS) while your cursor is in the center panel. This undoes your most recent edit in the result.
- **To abort the merge entirely:** Go to **Git > Abort Merge** from the top menu bar, or open the terminal (**Alt+F12** / **Option+F12**) and run `git merge --abort`. This returns your repository to the state before the merge started.
- **To start completely over:** Re-run the setup script from the terminal:
  ```bash
  cd exercises/01-simple-line-conflict
  ./setup.sh
  ```

## Understanding "Yours" vs "Theirs" Here

In this exercise, we are performing a **merge** (not a rebase), so:

- **Yours / Left panel** = `feature/update-branding` (the branch we are ON)
- **Theirs / Right panel** = `feature/update-version` (the branch being merged IN)

This is the intuitive mapping. In Exercise 08, you will see how this flips during a rebase.

## Verification

After completing the merge, verify your resolution:

```bash
# The file should have no conflict markers
grep -c "<<<<<<" main.go    # Should output 0 (or "no match")

# The file should compile
go build -o /dev/null .

# Check the version and name are what you intended
grep "AppVersion" main.go
grep "AppName" main.go

# Check git status -- should be clean
git status
```

In GoLand, you can also verify by:
- Opening the **Git > Log** tab and confirming the merge commit appears
- Running the app via **Run > Edit Configurations** to check the output

## Deep Dive: How Git Detects Conflicts

Git uses a **three-way merge** algorithm. Here is how it works:

1. Git finds the **merge base** -- the most recent common ancestor of both branches. In this exercise, that is the initial commit where `AppVersion = "1.0.0"`.

2. Git compares the merge base to each branch:
   - Base -> Ours: `"1.0.0"` changed to `"2.0.0"` (line was modified)
   - Base -> Theirs: `"1.0.0"` changed to `"1.5.0"` (line was modified)

3. When BOTH sides modify the same line (relative to the base), git declares a conflict.

4. If only ONE side modifies a line, git takes that change automatically (no conflict).

5. If NEITHER side modifies a line, git keeps the base version.

You can see the merge base yourself:

```bash
git merge-base feature/update-branding feature/update-version
```

Then view the file at that commit:

```bash
git show <commit-hash>:main.go
```

This three-way comparison is exactly what GoLand's merge tool shows you: your changes on the left, their changes on the right, and the result in the center. The differences highlighted in each side panel are relative to the common base.

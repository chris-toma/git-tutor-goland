# Exercise 07: Multi-File Conflict

## Concept

This exercise presents conflicts across **multiple files** that must be resolved **consistently**. Three files (`config/config.go`, `task/task.go`, `main.go`) all have conflicts, and the resolution of one file affects what makes sense in the others.

This is the reality of most real-world merge conflicts: changes span multiple files, and you cannot resolve them in isolation. If you choose YAML config in `config/config.go`, then `main.go` must use the YAML-loading code, and `task/task.go` must use the YAML-formatting code.

## Setup

```bash
cd exercises/07-multi-file-conflict
./setup.sh
```

Open `workspace/exercise-07` in GoLand.

## What Happened

1. **Initial commit**: Simple config system with `Config` struct, `Load()`, and `Validate()`. Task uses config values. Main wires them together.
2. **Branch `feature/yaml-config`**: Switches config to YAML file-based loading. Adds `Save()`, `YAMLPath` field, `Format` field. Adds `FormatWithConfig()` to task. Updates main for YAML.
3. **Branch `feature/env-config`**: Switches config to environment variables. Adds env var constants, `DebugMode` field, `Source` field, `PrintEnvHelp()`. Adds `DebugString()` to task. Updates main for env vars.
4. **Merge attempt**: While on `feature/yaml-config`, attempted to merge `feature/env-config`

## What the Conflict Looks Like

GoLand's **Resolve Conflicts** dialog will show THREE files with conflicts:

1. **`config/config.go`**: Different `Config` struct fields, different `Load()` implementations, different helper functions
2. **`task/task.go`**: Different additions to the `Task` type (format-aware output vs debug output), different `Validate()` enhancements
3. **`main.go`**: Different config loading patterns, different command handling, different output

## Shortcuts and UI Elements Used in This Exercise

| Action | Menu Path | Keyboard Shortcut |
|--------|-----------|-------------------|
| Resolve conflicts | **Git > Resolve Conflicts...** | — |
| Open Git tool window | **View > Tool Windows > Git** | **Alt+9** (Win/Linux) / **Cmd+9** (macOS) |
| Open Terminal | **View > Tool Windows > Terminal** | **Alt+F12** (Win/Linux) / **Option+F12** (macOS) |
| Commit changes | **Git > Commit...** | **Ctrl+K** (Win/Linux) / **Cmd+K** (macOS) |
| Apply non-conflicting changes | Magic wand icon in merge tool toolbar | — |
| Jump to next conflict | — | **F7** |
| Jump to previous conflict | — | **Shift+F7** |
| Optimize imports | **Code > Optimize Imports** | **Ctrl+Alt+O** (Win/Linux) / **Cmd+Option+O** (macOS) |
| Undo in center panel | — | **Ctrl+Z** (Win/Linux) / **Cmd+Z** (macOS) |

## Resolution Flow

```
  GoLand → Git > Resolve Conflicts...
       │
       ▼
  Dialog shows 3 files — resolve in dependency order:
       │
       ▼
  1. config/config.go ── double-click → resolve → [Apply]
       │                  (this determines your approach)
       ▼
  2. task/task.go ─────── double-click → resolve → [Apply]
       │                  (must match config choice!)
       ▼
  3. main.go ──────────── double-click → resolve → [Apply]
       │                  (must match both above!)
       ▼
  Ctrl+K/Cmd+K → [Commit] → go build ./... to verify → Done ✓
```

## Step-by-Step: Resolving in GoLand

### Step 1: Open the Resolve Conflicts Dialog

Go to the top menu bar and click **Git > Resolve Conflicts...**

A dialog titled **"Conflicts"** appears. You will see **three files** listed, each labeled **"Modified in both"**:

- `config/config.go`
- `task/task.go`
- `main.go`

On the right side of the dialog, you see buttons: **Accept Yours**, **Accept Theirs**, and **Merge...** These apply to whichever file is currently selected.

**Important:** Do NOT close this dialog after resolving the first file. After you click **Apply** in the merge tool, you return to this dialog to open the next file. You will work through all three files from this dialog.

### Step 2: Plan Your Resolution Strategy

Before resolving any individual file, decide on an overall approach:

**Option A -- YAML config only:** Accept the left side for most things.

**Option B -- Environment config only:** Accept the right side for most things.

**Option C -- Support both** (recommended): Combine both config sources. The config system loads from YAML first, then overrides with environment variables.

For this walkthrough, we will use **Option C**. Because the files depend on each other, resolve them in dependency order: `config/config.go` first, then `task/task.go`, then `main.go`.

### Step 3: Resolve `config/config.go` First

In the Conflicts dialog, double-click `config/config.go` (or select it and click **Merge...**). The three-way merge tool opens:

- **Left panel ("Yours")**: The `feature/yaml-config` version with `YAMLPath`, `Format` fields, `Save()` function, YAML-based `Load()`.
- **Right panel ("Theirs")**: The `feature/env-config` version with `DebugMode`, `Source` fields, `PrintEnvHelp()` function, env-var-based `Load()`.
- **Center panel ("Result")**: The merged output.

**Step 3a:** Click the **"Apply Non-Conflicting Changes"** button (magic wand icon) in the toolbar.

**Step 3b:** Press **F7** to jump to the first conflict. Work through each conflict region:

- **Config struct**: Include ALL fields from both sides. Click **`>>`** to accept the left side's fields, then **`<<`** to accept the right side's fields. Verify the center panel contains:
  ```go
  type Config struct {
      StoragePath     string
      MaxTasks        int
      DefaultPriority int
      Format          string
      YAMLPath        string
      DebugMode       bool
      Source          string
  }
  ```

- **`Load()` function** (press **F7**): This is the main conflict. Click in the center panel and write a combined version that loads YAML first, then overrides with env vars.

- **Helper functions** (press **F7** for each): Accept `Save()` from the left side (**`>>`**) and `PrintEnvHelp()` from the right side (**`<<`**).

- **`Validate()` function** (press **F7**): Merge the validation logic from both sides in the center panel.

**Step 3c:** Verify the status bar shows **"0 unresolved conflicts"**, then click **Apply** in the bottom-right corner. You return to the Conflicts dialog.

### Step 4: Resolve `task/task.go` Second

In the Conflicts dialog, double-click `task/task.go`. The three-way merge tool opens for this file.

**Step 4a:** Click the **"Apply Non-Conflicting Changes"** button (magic wand icon).

**Step 4b:** Press **F7** to navigate through the conflict regions:

- **New methods**: Accept `FormatWithConfig()` from the left side (**`>>`**) and `DebugString()` from the right side (**`<<`**).
- **`Validate()` changes**: Both sides added priority validation. Combine them in the center panel, ensuring consistency with the `Config` struct fields you chose in Step 3.

**Step 4c:** Verify **"0 unresolved conflicts"**, then click **Apply**. You return to the Conflicts dialog.

### Step 5: Resolve `main.go` Last

In the Conflicts dialog, double-click `main.go`. The three-way merge tool opens.

**Step 5a:** Click the **"Apply Non-Conflicting Changes"** button (magic wand icon).

**Step 5b:** Press **F7** to navigate through conflicts. Combine the main function logic:

- Config loading: Use the combined `Load()` function you created in Step 3.
- Commands: Keep both the `config-save` command from the left (**`>>`**) and the `env-help` command from the right (**`<<`**).
- Output: Use `FormatWithConfig()` for output, with `DebugString()` when debug mode is on.

**Step 5c:** Verify **"0 unresolved conflicts"**, then click **Apply**.

### Step 6: Verify Everything Compiles

After resolving all three files, the Conflicts dialog should show no remaining files (or you can close it).

Open the terminal by pressing **Alt+F12** (Win/Linux) or **Option+F12** (macOS), then run:

```bash
go build ./...
```

If there are compilation errors, they likely indicate an inconsistency between your file resolutions. Open the offending file, check for issues like missing imports or references to fields/functions you did not include, and fix them. Press **Ctrl+Alt+O** (Win/Linux) or **Cmd+Option+O** (macOS) to optimize imports in each file.

### Step 7: Commit

Commit the merge:

**Option A -- Commit dialog:** Press **Ctrl+K** (Win/Linux) or **Cmd+K** (macOS). You should see all three files listed under **Changes**: `config/config.go`, `task/task.go`, `main.go`. GoLand has pre-filled the merge commit message. Click **Commit**.

**Option B -- Terminal:** Press **Alt+F12** (Win/Linux) or **Option+F12** (macOS), then run:
```bash
git add config/config.go task/task.go main.go
git commit -m "merge YAML and environment config support"
```

### If Something Goes Wrong

- **To close the merge tool without saving:** Click **Cancel** (bottom-right, next to Apply) or press **Escape**. The conflict for that file remains unresolved and you can reopen it from **Git > Resolve Conflicts...**
- **To undo a change in the merge tool:** Press **Ctrl+Z** (Win/Linux) or **Cmd+Z** (macOS) while your cursor is in the center panel.
- **To abort the merge entirely:** Go to **Git > Abort Merge** from the top menu bar, or run `git merge --abort` in the terminal. This aborts the merge for ALL files, not just the current one.
- **To start completely over:** Re-run the setup script:
  ```bash
  cd exercises/07-multi-file-conflict
  ./setup.sh
  ```

## Understanding "Yours" vs "Theirs" Here

This is a **merge** -- consistent across all three files:

- **Yours / Left** = `feature/yaml-config` (you are on this branch)
- **Theirs / Right** = `feature/env-config` (being merged in)

## Verification

```bash
# No conflict markers in any file
grep -rc "<<<<<<" config/ task/ main.go   # All should be 0

# Code compiles cleanly
go build ./...

# Check config struct has all fields
grep -A10 "type Config struct" config/config.go

# Check task has both new methods
grep "^func " task/task.go

# Check main has both commands
grep -c "config-save\|env-help" main.go   # Should be 2

# Verify merge commit
git log --oneline --graph -5
```

## Deep Dive: Multi-File Consistency

### The Dependency Graph

In a multi-file conflict, the files have dependencies:

```
config/config.go  <-- defines Config struct and Load()
      |
      +---> task/task.go  <-- uses config values (priority, format)
      |
      +---> main.go  <-- calls config.Load(), task.NewTask(), etc.
```

Changes to `config/config.go` ripple through `task/task.go` and `main.go`. If you change the `Config` struct fields, you must update everywhere those fields are used.

### Resolution Order Matters

**Resolve foundation files first.** In this exercise:

1. `config/config.go` -- defines the data structures and loading logic
2. `task/task.go` -- uses config values
3. `main.go` -- wires everything together

If you resolve `main.go` first, you might reference a field or function that you later decide not to include when resolving `config/config.go`.

### Cross-File Conflicts in Real Projects

In large projects, a single merge might conflict in 10, 20, or more files. Strategies for managing this:

1. **Start with the data model.** Resolve structs, interfaces, and type definitions first.
2. **Then resolve the business logic.** Functions that operate on the data model.
3. **Then resolve the entry points.** Main functions, API handlers, CLI commands.
4. **Compile frequently.** After resolving each file, check if the project still compiles. Catch inconsistencies early.
5. **Use GoLand's "Resolve" dialog.** It shows all conflicted files at once, so you can see the full scope before starting.

### The "Resolve" Dialog in GoLand

GoLand's conflict resolution dialog (**Git > Resolve Conflicts...**) shows:

- A list of all files with conflicts
- The conflict type for each file (e.g., "Modified in both")
- Buttons to open the merge tool for each file
- A button to accept your version or their version for an entire file (useful when you know one side is correct for a particular file)

You can resolve files in any order, and you can go back and re-resolve a file if you realize your initial resolution was inconsistent with a later one (though this requires re-creating the conflict state, which is more complex).

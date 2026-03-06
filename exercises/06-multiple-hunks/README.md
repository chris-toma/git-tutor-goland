# Exercise 06: Multiple Hunks in One File

## Concept

This exercise presents **multiple separate conflict regions** (called "hunks") within a single file. Rather than one big conflict, you have 3-4 independent conflicts scattered throughout `cmd/cli.go`. Each hunk needs to be resolved individually, and your resolutions must be **consistent** with each other.

A "hunk" is git terminology for a contiguous block of changed lines. When multiple hunks in the same file conflict, git marks each one separately. This is common in large files where both branches made changes to several functions.

## Setup

```bash
cd exercises/06-multiple-hunks
./setup.sh
```

Open `workspace/exercise-06` in GoLand.

## What Happened

1. **Initial commit**: `cmd/cli.go` with `parseArgs()`, `printHelp()`, `printVersion()`, `executeCommand()`, and a `Run()` entry point
2. **Branch `feature/flag-support`**: Modifies `parseArgs()` to support `--verbose` and `--format` flags, updates `printHelp()` to document flags, modifies `executeCommand()` to use verbose mode and format, adds `Verbose` and `Format` fields to `Command` struct
3. **Branch `feature/subcommands`**: Modifies `parseArgs()` to support subcommands (`task add`, `config show`, `export json`), updates `printHelp()` with subcommand docs, rewrites `executeCommand()` to dispatch subcommands, adds `SubCommand` field to `Command` struct, adds new functions
4. **Merge attempt**: While on `feature/flag-support`, attempted to merge `feature/subcommands`

## What the Conflict Looks Like

You will see **multiple conflict markers** spread throughout the file:

- **Hunk 1**: The `Command` struct definition (different new fields)
- **Hunk 2**: The `parseArgs()` function (flag parsing vs subcommand parsing)
- **Hunk 3**: The `printHelp()` function (different help text)
- **Hunk 4**: The `executeCommand()` function (different dispatch logic)

Each hunk is separated by non-conflicting code (like `printVersion()` which neither branch changed).

## Shortcuts and UI Elements Used in This Exercise

| Action | Menu Path | Keyboard Shortcut |
|--------|-----------|-------------------|
| Resolve conflicts | **Git > Resolve Conflicts...** | — |
| Open Terminal | **View > Tool Windows > Terminal** | **Alt+F12** (Win/Linux) / **Option+F12** (macOS) |
| Commit changes | **Git > Commit...** | **Ctrl+K** (Win/Linux) / **Cmd+K** (macOS) |
| Apply non-conflicting changes | Magic wand icon in merge tool toolbar | — |
| Jump to next conflict | — | **F7** |
| Jump to previous conflict | — | **Shift+F7** |
| Undo in center panel | — | **Ctrl+Z** (Win/Linux) / **Cmd+Z** (macOS) |

## Resolution Flow

```
  GoLand → Git > Resolve Conflicts... → double-click cmd/cli.go
       │
       ▼
  Click ✨ (Apply Non-Conflicting Changes)
       │
       ▼
  F7 → Hunk 1 (Command struct) → >> then << (Accept Both)
       │
       ▼
  F7 → Hunk 2 (parseArgs) → edit center panel (combine both)
       │
       ▼
  F7 → Hunk 3 (printHelp) → edit center panel (combine help text)
       │
       ▼
  F7 → Hunk 4 (executeCommand) → edit center panel (combine logic)
       │
       ▼
  Status bar: "0 unresolved" → [Apply] → Ctrl+K/Cmd+K → Done ✓
```

## Step-by-Step: Resolving in GoLand

### Step 1: Open the Merge Tool

Go to the top menu bar and click **Git > Resolve Conflicts...**

A dialog titled **"Conflicts"** appears. You will see one file listed:

- `cmd/cli.go` -- labeled **"Modified in both"**

Double-click `cmd/cli.go`, or select it and click **Merge...**

GoLand opens the three-way merge tool with three panels.

### Step 2: Get an Overview

Before resolving anything, scroll through all three panels to see the full picture. Red-highlighted regions are conflicts. Count them -- you should see **3-4 distinct conflict hunks** spread throughout the file:

1. The `Command` struct definition (near the top)
2. The `parseArgs()` function
3. The `printHelp()` function
4. The `executeCommand()` function

Non-conflicting code (like `printVersion()`) sits between the conflict regions, shown without red highlighting.

Check the status bar at the bottom of the merge tool -- it shows the total number of differences and unresolved conflicts (e.g., **"X unresolved conflicts"**).

### Step 3: Apply Non-Conflicting Changes

Click the **"Apply Non-Conflicting Changes"** button (magic wand icon) in the merge tool toolbar. This resolves the green-highlighted regions automatically -- parts of the file that only one side changed (like `printVersion()` and the `Run()` function).

The status bar updates to show fewer unresolved conflicts.

### Step 4: Navigate to the First Conflict

Press **F7** to jump to the first unresolved conflict (red region). This should be the `Command` struct. The status bar at the bottom shows which difference you are on (e.g., **"3 of 12 differences, 4 unresolved conflicts"**).

Throughout this exercise, use **F7** to move forward and **Shift+F7** to move backward between conflicts. This is much faster than scrolling and ensures you do not accidentally skip one.

### Step 5: Resolve Hunk 1 -- The `Command` Struct

Look at the red-highlighted struct definition:

- **Left panel**: Adds `Verbose bool` and `Format string` fields.
- **Right panel**: Adds `SubCommand string` field.

The correct resolution includes ALL fields. Click the **`>>`** arrow in the left gutter to accept the left side's fields, then click the **`<<`** arrow in the right gutter to accept the right side's field as well. This adds both sets of fields to the center panel.

Verify the center panel shows:

```go
type Command struct {
    Name       string
    SubCommand string
    Args       []string
    Verbose    bool
    Format     string
}
```

If the field order needs adjusting, click in the center panel and rearrange the lines. Use **Ctrl+Z** / **Cmd+Z** to undo mistakes.

### Step 6: Resolve Hunk 2 -- `parseArgs()`

Press **F7** to jump to the next conflict -- the `parseArgs()` function. This is the hardest hunk because both sides fundamentally changed how arguments are parsed:

- **Left panel**: Iterates through args looking for flags (`--verbose`, `--format`)
- **Right panel**: Looks for known command prefixes to detect subcommands (`task`, `config`, `export`)

Neither side alone is sufficient. You need a parser that handles BOTH flags and subcommands. Click in the center panel at the `parseArgs` location and type the combined implementation. You can start by clicking **`>>`** to accept the left side as a base, then edit the center panel to add subcommand detection:

```go
func parseArgs(args []string) (Command, error) {
    if len(args) < 2 {
        return Command{}, fmt.Errorf("no command specified")
    }

    cmd := Command{
        Format: "text",
    }

    remaining := args[1:]
    var positional []string

    for i := 0; i < len(remaining); i++ {
        arg := remaining[i]

        switch {
        case arg == "--verbose" || arg == "-v":
            cmd.Verbose = true
        case strings.HasPrefix(arg, "--format="):
            cmd.Format = strings.TrimPrefix(arg, "--format=")
        case arg == "--format" || arg == "-f":
            if i+1 < len(remaining) {
                i++
                cmd.Format = remaining[i]
            } else {
                return Command{}, fmt.Errorf("--format requires a value")
            }
        case strings.HasPrefix(arg, "-"):
            return Command{}, fmt.Errorf("unknown flag: %s", arg)
        default:
            positional = append(positional, arg)
        }
    }

    if len(positional) == 0 {
        return Command{}, fmt.Errorf("no command specified")
    }

    cmd.Name = strings.ToLower(positional[0])

    // Check for subcommands
    if len(positional) >= 2 {
        switch cmd.Name {
        case "task", "config", "export":
            cmd.SubCommand = strings.ToLower(positional[1])
            cmd.Args = positional[2:]
            return cmd, nil
        }
    }

    cmd.Args = positional[1:]
    return cmd, nil
}
```

### Step 7: Resolve Hunk 3 -- `printHelp()`

Press **F7** to jump to the next conflict -- the `printHelp()` function. Both sides updated the help text with different information:

- **Left panel**: Documents the `--verbose` and `--format` flags
- **Right panel**: Documents subcommands (`task add`, `config show`, `export json`, etc.)

Click in the center panel and write a combined version that documents both subcommands AND flags:

```go
func printHelp() {
    fmt.Println("TaskManager - A simple task management CLI")
    fmt.Println()
    fmt.Println("Usage:")
    fmt.Println("  taskmanager [flags] <command> [subcommand] [arguments]")
    fmt.Println()
    fmt.Println("Commands:")
    fmt.Println("  task add <title>    Add a new task")
    fmt.Println("  task list           List all tasks")
    fmt.Println("  task done <id>      Mark a task as completed")
    fmt.Println("  task delete <id>    Delete a task")
    fmt.Println("  config show         Show current configuration")
    fmt.Println("  config set <k> <v>  Set a configuration value")
    fmt.Println("  export json         Export tasks as JSON")
    fmt.Println("  export csv          Export tasks as CSV")
    fmt.Println("  help                Show this help message")
    fmt.Println("  version             Show version information")
    fmt.Println()
    fmt.Println("Flags:")
    fmt.Println("  -v, --verbose          Enable verbose output")
    fmt.Println("  -f, --format <format>  Output format: text, json, csv")
}
```

### Step 8: Resolve Hunk 4 -- `executeCommand()`

Press **F7** to jump to the next conflict -- the `executeCommand()` function.

- **Left panel**: Adds verbose logging before executing commands
- **Right panel**: Replaces the simple switch with subcommand dispatching to `executeTaskCommand`, `executeConfigCommand`, `executeExportCommand`

Combine both: keep the verbose logging from the left and the subcommand dispatch from the right. Click in the center panel and write:

```go
func executeCommand(cmd Command) error {
    if cmd.Verbose {
        fmt.Printf("[verbose] Executing command: %s", cmd.Name)
        if cmd.SubCommand != "" {
            fmt.Printf(" %s", cmd.SubCommand)
        }
        fmt.Printf(" (format: %s)\n", cmd.Format)
    }

    switch cmd.Name {
    case "task":
        return executeTaskCommand(cmd)
    case "config":
        return executeConfigCommand(cmd)
    case "export":
        return executeExportCommand(cmd)
    case "help":
        printHelp()
        return nil
    case "version":
        printVersion()
        return nil
    default:
        return fmt.Errorf("unknown command: %s (try 'help')", cmd.Name)
    }
}
```

### Step 9: Verify Subcommand Handler Functions

Press **F7** to check for any remaining conflicts. The subcommand handler functions from the right side (`executeTaskCommand`, `executeConfigCommand`, `executeExportCommand`) should be present in the result. They may have been accepted automatically in Step 3, or you may need to click **`<<`** to accept them from the right panel.

The status bar should show **"0 unresolved conflicts"**.

### Step 10: Save and Commit

1. Click the **Apply** button in the bottom-right corner of the merge tool.

2. Commit the merge:

   **Option A -- Commit dialog:** Press **Ctrl+K** (Win/Linux) or **Cmd+K** (macOS). Verify `cmd/cli.go` is under **Changes**. Click **Commit**.

   **Option B -- Terminal:** Press **Alt+F12** (Win/Linux) or **Option+F12** (macOS), then run:
   ```bash
   git add cmd/cli.go
   git commit -m "merge flag support and subcommand support"
   ```

### If Something Goes Wrong

- **To close the merge tool without saving:** Click **Cancel** (bottom-right, next to Apply) or press **Escape**. The conflict remains unresolved.
- **To undo a change in the merge tool:** Press **Ctrl+Z** (Win/Linux) or **Cmd+Z** (macOS) while your cursor is in the center panel.
- **To abort the merge entirely:** Go to **Git > Abort Merge** from the top menu bar, or run `git merge --abort` in the terminal (**Alt+F12** / **Option+F12**).
- **To start completely over:** Re-run the setup script:
  ```bash
  cd exercises/06-multiple-hunks
  ./setup.sh
  ```

## Understanding "Yours" vs "Theirs" Here

This is a **merge**:

- **Yours / Left** = `feature/flag-support` (you are on this branch)
- **Theirs / Right** = `feature/subcommands` (being merged in)

## Verification

```bash
# No conflict markers
grep -c "<<<<<<" cmd/cli.go   # Should be 0

# Code compiles
go build ./...

# Command struct has all fields
grep -A6 "type Command struct" cmd/cli.go

# All functions present
grep "^func " cmd/cli.go

# Verify the merge
git log --oneline --graph -5
```

## Deep Dive: Conflict Hunks

### What Is a Hunk?

In git's diff format, a "hunk" is a contiguous block of changed lines, along with a few lines of surrounding context. When you run `git diff`, each hunk starts with a line like:

```
@@ -10,7 +10,9 @@ func someFunction() {
```

This tells you: starting at line 10 in the old file (7 lines) and line 10 in the new file (9 lines).

### Why Multiple Hunks Conflict

When both branches change the same file but in different regions, git can often merge them automatically -- each change applies cleanly to its own region. But when both branches change the SAME regions (like both modifying `parseArgs()`), each overlapping region becomes a separate conflict hunk.

### Consistency Between Hunks

The hardest part of multi-hunk conflicts is maintaining **consistency**. If you decide in Hunk 1 to keep both `Verbose` and `SubCommand` fields in the struct, then in Hunk 2 your `parseArgs()` must populate both fields, and in Hunk 4 your `executeCommand()` must use both. An inconsistent resolution will compile but behave incorrectly (or not compile at all if you reference a field you did not include).

**Strategy**: Before resolving any individual hunk, read all of them to form a mental model of how the combined code should work. Then resolve them in order, keeping your overall plan in mind.

### Using F7/Shift+F7 Effectively

GoLand's conflict navigation (F7/Shift+F7) is much faster than scrolling. After resolving a hunk:

1. Press **F7** to jump to the next one
2. Resolve it
3. Repeat until GoLand reports "No more differences"

This ensures you do not accidentally skip a conflict hunk -- a surprisingly common mistake that results in conflict markers being committed to the repository.

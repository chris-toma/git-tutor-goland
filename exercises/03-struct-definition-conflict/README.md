# Exercise 03: Struct Definition Conflict

## Concept

This exercise demonstrates a conflict where both branches **add new fields** to the same struct. Unlike Exercise 02, where the two versions were competing alternatives, here both sets of changes are **additive** -- the correct resolution is to keep ALL new fields from both branches.

This is extremely common in real projects: two developers independently add fields to the same data model. The resolution is straightforward (keep everything), but you need to ensure the rest of the code (constructors, formatting functions, helper methods) is also updated consistently.

## Setup

```bash
cd exercises/03-struct-definition-conflict
./setup.sh
```

Open `workspace/exercise-03` in GoLand.

## What Happened

1. **Initial commit**: `Task` struct with `ID int`, `Title string`, `Done bool`
2. **Branch `feature/priority-and-tags`**: Adds `Priority int`, `Tags []string`, `CreatedAt time.Time` to the struct, plus priority constants, tag methods, and updated `String()` and `NewTask()`
3. **Branch `feature/due-date-and-category`**: Adds `DueDate time.Time`, `Category string`, `Notes string` to the struct, plus due date methods, note methods, and updated `String()` and `NewTask()`
4. **Merge attempt**: While on `feature/priority-and-tags`, attempted to merge `feature/due-date-and-category`

## What the Conflict Looks Like

The conflict will span multiple areas of `task/task.go`:

1. **Import block**: One branch imports `"strings"` and `"time"`, the other imports only `"time"`
2. **Struct definition**: Both branches added different fields after the original three
3. **`String()` method**: Both branches changed the formatting to include their new fields
4. **`NewTask()` function**: Both branches updated the constructor with their new default values
5. **New methods**: Each branch added unique methods (non-conflicting, but adjacent to conflicts)

## Shortcuts and UI Elements Used in This Exercise

| Action | Menu Path | Keyboard Shortcut |
|--------|-----------|-------------------|
| Resolve conflicts | **Git > Resolve Conflicts...** | — |
| Open Terminal | **View > Tool Windows > Terminal** | **Alt+F12** (Win/Linux) / **Option+F12** (macOS) |
| Commit changes | **Git > Commit...** | **Ctrl+K** (Win/Linux) / **Cmd+K** (macOS) |
| Apply non-conflicting changes | Magic wand icon in merge tool toolbar | — |
| Jump to next difference | — | **F7** |
| Jump to previous difference | — | **Shift+F7** |
| Optimize imports | **Code > Optimize Imports** | **Ctrl+Alt+O** (Win/Linux) / **Cmd+Option+O** (macOS) |
| Undo in center panel | — | **Ctrl+Z** (Win/Linux) / **Cmd+Z** (macOS) |

## Resolution Flow

```
  GoLand → Git > Resolve Conflicts... → double-click task/task.go
       │
       ▼
  Click ✨ (Apply Non-Conflicting Changes)
       │
       ▼
  Multiple conflicts (struct, constructor, String method)
       │
       ▼
  For struct: click >> then << ("Accept Both" — keep ALL fields)
       │
       ▼
  For other conflicts: edit center panel to combine
       │
       ▼
  F7 to check no conflicts remain
       │
       ▼
  Click [Apply] → Ctrl+K/Cmd+K → [Commit] → Done ✓
```

## Step-by-Step: Resolving in GoLand

### Step 1: Open the Merge Dialog

Go to the top menu bar and click **Git > Resolve Conflicts...**

A dialog titled **"Conflicts"** appears. You will see one file listed:

- `task/task.go` -- labeled **"Modified in both"**

### Step 2: Open the Three-Way Merge Tool

Double-click `task/task.go` in the conflict list, or select it and click **Merge...**

GoLand opens the three-way merge tool with three side-by-side panels:

- **Left panel ("Yours")**: The `feature/priority-and-tags` version. Scroll through and notice: imports `"fmt"`, `"strings"`, `"time"`, the struct has `Priority int`, `Tags []string`, `CreatedAt time.Time`, and there are `AddTag()`/`HasTag()` methods.
- **Right panel ("Theirs")**: The `feature/due-date-and-category` version. Notice: imports `"fmt"`, `"time"`, the struct has `DueDate time.Time`, `Category string`, `Notes string`, and there are `SetDueDate()`/`IsOverdue()`/`AddNote()` methods.
- **Center panel ("Result")**: The final merged output, partially filled with non-conflicting content.

You will see multiple red-highlighted conflict regions scattered through the file (imports, struct, `String()`, `NewTask()`). Press **F7** to jump between them and get a sense of how many there are.

### Step 3: Apply Non-Conflicting Changes

Click the **"Apply Non-Conflicting Changes"** button (magic wand icon) in the merge tool toolbar at the top. This auto-resolves sections where only one side made changes (green-highlighted regions). Check the status bar at the bottom -- it will update to show only the remaining unresolved conflicts.

### Step 4: Resolve the Import Block

Press **F7** to jump to the first conflict region (the import block). Both sides added different imports, and you need all of them:

```go
import (
    "fmt"
    "strings"
    "time"
)
```

Look at the left panel's import block and the right panel's import block. Click the **`>>`** arrow to accept the left side's imports into the center panel. Then click in the center panel and manually add any missing imports from the right side (e.g., if `"time"` is not already present, add it).

Alternatively, you can resolve this later: accept either side, then after saving the merge, open the file in the editor and press **Ctrl+Alt+O** (Win/Linux) or **Cmd+Option+O** (macOS) to run **Optimize Imports**, which will add missing imports and remove duplicates automatically.

### Step 5: Resolve the Struct Definition

Press **F7** to jump to the next conflict -- the `Task` struct definition. Both sides added new fields after the original three (`ID`, `Title`, `Done`). The correct resolution is to include ALL fields from both branches.

Look at the gutter between the left and center panels -- find the **`>>`** arrow for this region. Look at the gutter between the right and center panels -- find the **`<<`** arrow. You want both sets of fields. Click **`>>`** to accept the left side's fields, then click **`<<`** for the right side's fields to add those as well. This is the "Accept Both" approach.

Verify the center panel shows all fields:

```go
type Task struct {
    ID        int
    Title     string
    Done      bool
    Priority  int
    Tags      []string
    CreatedAt time.Time
    DueDate   time.Time
    Category  string
    Notes     string
}
```

If the field order looks wrong or there are duplicates, click in the center panel and edit directly. Use **Ctrl+Z** / **Cmd+Z** to undo mistakes.

### Step 6: Resolve the `String()` Method

Press **F7** to jump to the next conflict -- the `String()` method. Both branches modified it to display their new fields. Neither side's version alone is complete. You need to **manually combine** them.

Click in the center panel at the location of the `String()` method. You can start by clicking **`>>`** to accept the left side as a base, then edit the center panel to add the right side's formatting for `Category`, `DueDate`, and `Notes`. Or type the full combined version directly:

```go
func (t Task) String() string {
    status := "[ ]"
    if t.Done {
        status = "[x]"
    }

    priorityStr := ""
    switch t.Priority {
    case PriorityHigh:
        priorityStr = " [HIGH]"
    case PriorityMedium:
        priorityStr = " [MED]"
    case PriorityLow:
        priorityStr = " [LOW]"
    }

    categoryStr := ""
    if t.Category != "" {
        categoryStr = fmt.Sprintf(" (%s)", t.Category)
    }

    tagStr := ""
    if len(t.Tags) > 0 {
        tagStr = " {" + strings.Join(t.Tags, ", ") + "}"
    }

    dueStr := ""
    if !t.DueDate.IsZero() {
        dueStr = fmt.Sprintf(" due:%s", t.DueDate.Format("2006-01-02"))
    }

    return fmt.Sprintf("%s #%d: %s%s%s%s%s (created: %s)",
        status, t.ID, t.Title, priorityStr, categoryStr, tagStr, dueStr,
        t.CreatedAt.Format("2006-01-02"))
}
```

### Step 7: Resolve the `NewTask()` Function

Press **F7** to jump to the next conflict -- the `NewTask()` function. Both branches updated it with their new default values. Combine both constructors by clicking in the center panel and writing a version that initializes ALL fields:

```go
func NewTask(id int, title string) Task {
    return Task{
        ID:        id,
        Title:     title,
        Done:      false,
        Priority:  PriorityMedium,
        Tags:      []string{},
        CreatedAt: time.Now(),
        Category:  "general",
        Notes:     "",
    }
}
```

### Step 8: Verify All New Methods Are Present

Both branches added unique helper methods. Scroll through the center panel (or press **F7** to check for any remaining conflicts) and verify these methods all appear in the result:

- From the left: `AddTag()`, `HasTag()`
- From the right: `SetDueDate()`, `IsOverdue()`, `AddNote()`

These may have been resolved automatically by "Apply Non-Conflicting Changes" in Step 3. If any are missing or still conflicting, accept them with **`>>`** or **`<<`** as appropriate.

The status bar at the bottom should show **"0 unresolved conflicts"**.

### Step 9: Save and Commit

1. Click the **Apply** button in the bottom-right corner of the merge tool. The file is saved and marked as resolved.

2. Commit the merge:

   **Option A -- Commit dialog:** Press **Ctrl+K** (Win/Linux) or **Cmd+K** (macOS). Verify `task/task.go` is listed under **Changes**. GoLand has pre-filled the merge commit message. Click **Commit**.

   **Option B -- Terminal:** Press **Alt+F12** (Win/Linux) or **Option+F12** (macOS), then run:
   ```bash
   git add task/task.go
   git commit -m "merge priority/tags and due-date/category features"
   ```

### If Something Goes Wrong

- **To close the merge tool without saving:** Click **Cancel** (bottom-right, next to Apply) or press **Escape**. The conflict remains unresolved.
- **To undo a change in the merge tool:** Press **Ctrl+Z** (Win/Linux) or **Cmd+Z** (macOS) while your cursor is in the center panel.
- **To abort the merge entirely:** Go to **Git > Abort Merge** from the top menu bar, or run `git merge --abort` in the terminal (**Alt+F12** / **Option+F12**).
- **To start completely over:** Re-run the setup script:
  ```bash
  cd exercises/03-struct-definition-conflict
  ./setup.sh
  ```

## Understanding "Yours" vs "Theirs" Here

This is a **merge**:

- **Yours / Left** = `feature/priority-and-tags` (you are on this branch)
- **Theirs / Right** = `feature/due-date-and-category` (being merged in)

## Verification

```bash
# No conflict markers
grep -c "<<<<<<" task/task.go   # Should be 0

# Code compiles
go build ./...

# Struct has all fields
grep -A12 "type Task struct" task/task.go
# Should show: ID, Title, Done, Priority, Tags, CreatedAt, DueDate, Category, Notes

# All methods exist
grep "^func" task/task.go
# Should include: String, NewTask, ToggleDone, AddTag, HasTag, SetDueDate, IsOverdue, AddNote

# Verify the merge commit
git log --oneline --graph -5
```

## Deep Dive: Additive Conflicts and "Accept Both"

### Why Additive Changes Still Conflict

Even though both branches are adding NEW fields (not modifying existing ones), git sees a conflict because both branches changed the same region of the file. Git works on text lines, not Go syntax. When both branches insert new lines at the same position in the file (after `Done bool`), git cannot know the correct order to combine them.

### When "Accept Both" Is Safe

"Accept Both" works well when:

- Both sides add new, independent items to a list (struct fields, imports, enum values)
- The order of the items does not matter semantically
- There are no duplicates between the two sides

"Accept Both" can cause problems when:

- Both sides are alternative implementations of the same thing
- Order matters (e.g., function calls that depend on previous state)
- One side's additions depend on the other side NOT existing

### Keeping the Code Consistent

The tricky part of struct conflicts is not the struct itself -- it is everything else. When you add fields to a struct, you must also update:

1. **Constructors** (`NewTask`) to initialize the new fields
2. **Formatters** (`String`) to display the new fields
3. **Serialization** (JSON tags, database mappings) if applicable
4. **Tests** to cover the new fields

In this exercise, both branches updated the constructor and formatter, creating additional conflicts. In real projects, you might also need to update tests, API handlers, database migrations, and documentation.

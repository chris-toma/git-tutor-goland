#!/bin/bash
set -e

echo "=============================================="
echo "  Exercise 09: Interactive Rebase -- Squash"
echo "=============================================="
echo ""

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
WORKSPACE="$SCRIPT_DIR/../../workspace/exercise-09"

# Clean up any existing workspace
if [ -d "$WORKSPACE" ]; then
    echo "Removing existing workspace..."
    rm -rf "$WORKSPACE"
fi

# Create workspace directory
mkdir -p "$WORKSPACE/task"
cd "$WORKSPACE"

# Initialize git repo
git init
git config user.email "learner@example.com"
git config user.name "Git Learner"

# Create go.mod
cat > go.mod << 'GOMOD'
module taskmanager

go 1.21
GOMOD

# Create initial task/task.go
cat > task/task.go << 'GOFILE'
package task

import "fmt"

// Task represents a to-do item.
type Task struct {
	ID       int
	Title    string
	Done     bool
	Priority int
}

// NewTask creates a task.
func NewTask(id int, title string) Task {
	return Task{ID: id, Title: title, Priority: 2}
}

// String formats the task for display.
func (t Task) String() string {
	status := "[ ]"
	if t.Done {
		status = "[x]"
	}
	return fmt.Sprintf("%s #%d: %s", status, t.ID, t.Title)
}
GOFILE

# Create main.go
cat > main.go << 'GOFILE'
package main

import (
	"fmt"

	"taskmanager/task"
)

func main() {
	t := task.NewTask(1, "Example task")
	fmt.Println(t)
}
GOFILE

# Initial commit on main
git add .
git commit -m "initial commit: basic task struct"

# Create feature branch and make 5 commits
git checkout -b feature/task-enhancements

# Commit 1: Add priority display
cat > task/task.go << 'GOFILE'
package task

import "fmt"

// Priority levels
const (
	PriorityLow    = 1
	PriorityMedium = 2
	PriorityHigh   = 3
)

// Task represents a to-do item.
type Task struct {
	ID       int
	Title    string
	Done     bool
	Priority int
}

// NewTask creates a task with medium priority.
func NewTask(id int, title string) Task {
	return Task{ID: id, Title: title, Priority: PriorityMedium}
}

// PriorityLabel returns a human-readable priority string.
func (t Task) PriorityLabel() string {
	switch t.Priority {
	case PriorityLow:
		return "LOW"
	case PriorityMedium:
		return "MEDIUM"
	case PriorityHigh:
		return "HIGH"
	default:
		return "UNKNOWN"
	}
}

// String formats the task for display.
func (t Task) String() string {
	status := "[ ]"
	if t.Done {
		status = "[x]"
	}
	return fmt.Sprintf("%s #%d [%s]: %s", status, t.ID, t.PriorityLabel(), t.Title)
}
GOFILE

git add .
git commit -m "add priority constants and priority label display"

# Commit 2: Change priority display format (conflicts with commit 1)
cat > task/task.go << 'GOFILE'
package task

import "fmt"

// Priority levels
const (
	PriorityLow    = 1
	PriorityMedium = 2
	PriorityHigh   = 3
)

// Task represents a to-do item.
type Task struct {
	ID       int
	Title    string
	Done     bool
	Priority int
}

// NewTask creates a task with medium priority.
func NewTask(id int, title string) Task {
	return Task{ID: id, Title: title, Priority: PriorityMedium}
}

// PriorityLabel returns a human-readable priority string.
func (t Task) PriorityLabel() string {
	switch t.Priority {
	case PriorityLow:
		return "low"
	case PriorityMedium:
		return "med"
	case PriorityHigh:
		return "high"
	default:
		return "???"
	}
}

// PriorityIcon returns an icon representing the priority level.
func (t Task) PriorityIcon() string {
	switch t.Priority {
	case PriorityLow:
		return "."
	case PriorityMedium:
		return "!"
	case PriorityHigh:
		return "!!!"
	default:
		return "?"
	}
}

// String formats the task for display.
func (t Task) String() string {
	status := "[ ]"
	if t.Done {
		status = "[x]"
	}
	return fmt.Sprintf("%s %s #%d (%s): %s", status, t.PriorityIcon(), t.ID, t.PriorityLabel(), t.Title)
}
GOFILE

git add .
git commit -m "refine priority display with icons and lowercase labels"

# Commit 3: Add validation
cat > task/task.go << 'GOFILE'
package task

import (
	"fmt"
	"strings"
)

// Priority levels
const (
	PriorityLow    = 1
	PriorityMedium = 2
	PriorityHigh   = 3
)

// Task represents a to-do item.
type Task struct {
	ID       int
	Title    string
	Done     bool
	Priority int
}

// NewTask creates a task with medium priority.
func NewTask(id int, title string) Task {
	return Task{ID: id, Title: strings.TrimSpace(title), Priority: PriorityMedium}
}

// Validate checks if the task is valid.
func (t Task) Validate() error {
	if t.Title == "" {
		return fmt.Errorf("task title cannot be empty")
	}
	if len(t.Title) > 200 {
		return fmt.Errorf("task title too long (max 200 characters)")
	}
	if t.Priority < PriorityLow || t.Priority > PriorityHigh {
		return fmt.Errorf("invalid priority %d (must be %d-%d)", t.Priority, PriorityLow, PriorityHigh)
	}
	return nil
}

// PriorityLabel returns a human-readable priority string.
func (t Task) PriorityLabel() string {
	switch t.Priority {
	case PriorityLow:
		return "low"
	case PriorityMedium:
		return "med"
	case PriorityHigh:
		return "high"
	default:
		return "???"
	}
}

// PriorityIcon returns an icon representing the priority level.
func (t Task) PriorityIcon() string {
	switch t.Priority {
	case PriorityLow:
		return "."
	case PriorityMedium:
		return "!"
	case PriorityHigh:
		return "!!!"
	default:
		return "?"
	}
}

// String formats the task for display.
func (t Task) String() string {
	status := "[ ]"
	if t.Done {
		status = "[x]"
	}
	return fmt.Sprintf("%s %s #%d (%s): %s", status, t.PriorityIcon(), t.ID, t.PriorityLabel(), t.Title)
}
GOFILE

git add .
git commit -m "add task validation and title trimming"

# Commit 4: Improve validation (conflicts with commit 3)
cat > task/task.go << 'GOFILE'
package task

import (
	"fmt"
	"strings"
	"unicode"
)

// Priority levels
const (
	PriorityLow    = 1
	PriorityMedium = 2
	PriorityHigh   = 3
)

// ValidationError contains details about why a task is invalid.
type ValidationError struct {
	Field   string
	Message string
}

func (e ValidationError) Error() string {
	return fmt.Sprintf("validation error on %s: %s", e.Field, e.Message)
}

// Task represents a to-do item.
type Task struct {
	ID       int
	Title    string
	Done     bool
	Priority int
}

// NewTask creates a task with medium priority.
func NewTask(id int, title string) Task {
	return Task{ID: id, Title: strings.TrimSpace(title), Priority: PriorityMedium}
}

// Validate checks if the task is valid.
func (t Task) Validate() error {
	if t.Title == "" {
		return ValidationError{Field: "title", Message: "cannot be empty"}
	}
	if len(t.Title) > 200 {
		return ValidationError{Field: "title", Message: fmt.Sprintf("too long (%d chars, max 200)", len(t.Title))}
	}
	if !startsWithLetter(t.Title) {
		return ValidationError{Field: "title", Message: "must start with a letter"}
	}
	if t.Priority < PriorityLow || t.Priority > PriorityHigh {
		return ValidationError{Field: "priority", Message: fmt.Sprintf("invalid value %d (must be %d-%d)", t.Priority, PriorityLow, PriorityHigh)}
	}
	return nil
}

// startsWithLetter checks if a string starts with a Unicode letter.
func startsWithLetter(s string) bool {
	for _, r := range s {
		return unicode.IsLetter(r)
	}
	return false
}

// PriorityLabel returns a human-readable priority string.
func (t Task) PriorityLabel() string {
	switch t.Priority {
	case PriorityLow:
		return "low"
	case PriorityMedium:
		return "med"
	case PriorityHigh:
		return "high"
	default:
		return "???"
	}
}

// PriorityIcon returns an icon representing the priority level.
func (t Task) PriorityIcon() string {
	switch t.Priority {
	case PriorityLow:
		return "."
	case PriorityMedium:
		return "!"
	case PriorityHigh:
		return "!!!"
	default:
		return "?"
	}
}

// String formats the task for display.
func (t Task) String() string {
	status := "[ ]"
	if t.Done {
		status = "[x]"
	}
	return fmt.Sprintf("%s %s #%d (%s): %s", status, t.PriorityIcon(), t.ID, t.PriorityLabel(), t.Title)
}
GOFILE

git add .
git commit -m "improve validation with custom error type and title check"

# Commit 5: Add task completion timestamp
cat > task/task.go << 'GOFILE'
package task

import (
	"fmt"
	"strings"
	"time"
	"unicode"
)

// Priority levels
const (
	PriorityLow    = 1
	PriorityMedium = 2
	PriorityHigh   = 3
)

// ValidationError contains details about why a task is invalid.
type ValidationError struct {
	Field   string
	Message string
}

func (e ValidationError) Error() string {
	return fmt.Sprintf("validation error on %s: %s", e.Field, e.Message)
}

// Task represents a to-do item.
type Task struct {
	ID          int
	Title       string
	Done        bool
	Priority    int
	CompletedAt time.Time
}

// NewTask creates a task with medium priority.
func NewTask(id int, title string) Task {
	return Task{ID: id, Title: strings.TrimSpace(title), Priority: PriorityMedium}
}

// MarkDone marks the task as completed and records the timestamp.
func (t *Task) MarkDone() {
	t.Done = true
	t.CompletedAt = time.Now()
}

// Validate checks if the task is valid.
func (t Task) Validate() error {
	if t.Title == "" {
		return ValidationError{Field: "title", Message: "cannot be empty"}
	}
	if len(t.Title) > 200 {
		return ValidationError{Field: "title", Message: fmt.Sprintf("too long (%d chars, max 200)", len(t.Title))}
	}
	if !startsWithLetter(t.Title) {
		return ValidationError{Field: "title", Message: "must start with a letter"}
	}
	if t.Priority < PriorityLow || t.Priority > PriorityHigh {
		return ValidationError{Field: "priority", Message: fmt.Sprintf("invalid value %d (must be %d-%d)", t.Priority, PriorityLow, PriorityHigh)}
	}
	return nil
}

// startsWithLetter checks if a string starts with a Unicode letter.
func startsWithLetter(s string) bool {
	for _, r := range s {
		return unicode.IsLetter(r)
	}
	return false
}

// PriorityLabel returns a human-readable priority string.
func (t Task) PriorityLabel() string {
	switch t.Priority {
	case PriorityLow:
		return "low"
	case PriorityMedium:
		return "med"
	case PriorityHigh:
		return "high"
	default:
		return "???"
	}
}

// PriorityIcon returns an icon representing the priority level.
func (t Task) PriorityIcon() string {
	switch t.Priority {
	case PriorityLow:
		return "."
	case PriorityMedium:
		return "!"
	case PriorityHigh:
		return "!!!"
	default:
		return "?"
	}
}

// String formats the task for display.
func (t Task) String() string {
	status := "[ ]"
	if t.Done {
		status = fmt.Sprintf("[x %s]", t.CompletedAt.Format("Jan 02"))
	}
	return fmt.Sprintf("%s %s #%d (%s): %s", status, t.PriorityIcon(), t.ID, t.PriorityLabel(), t.Title)
}
GOFILE

git add .
git commit -m "add completion timestamp and MarkDone method"

echo ""
echo "=============================================="
echo "  Setup Complete!"
echo "=============================================="
echo ""
echo "The feature branch has 5 commits that you need to squash."
echo ""
echo "Current commit history on feature/task-enhancements:"
git log --oneline
echo ""
echo "Your task: Use interactive rebase to squash these 5 commits"
echo "into 2 commits:"
echo "  1. Priority display (commits 1 + 2)"
echo "  2. Validation and completion (commits 3 + 4 + 5)"
echo ""
echo "Conflicts will arise because commits 2 and 4 modify the same"
echo "lines as commits 1 and 3."
echo ""
echo "Next steps:"
echo "  1. Open this directory in GoLand:"
echo "     $WORKSPACE"
echo "  2. Follow the exercise README at:"
echo "     $SCRIPT_DIR/README.md"
echo ""
echo "Note: This exercise does NOT start in a conflict state."
echo "You will trigger the conflict yourself during interactive rebase."
echo ""

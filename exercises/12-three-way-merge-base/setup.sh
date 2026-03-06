#!/bin/bash
set -e

echo "=============================================="
echo "  Exercise 12: Three-Way Merge -- Understanding"
echo "                the Base"
echo "=============================================="
echo ""

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
WORKSPACE="$SCRIPT_DIR/../../workspace/exercise-12"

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

# Create task/task.go with base validation
cat > task/task.go << 'GOFILE'
package task

import (
	"fmt"
	"strings"
)

// Task represents a to-do item.
type Task struct {
	ID          int
	Title       string
	Description string
	Done        bool
	Priority    int
}

// NewTask creates a task with defaults.
func NewTask(id int, title string) Task {
	return Task{
		ID:       id,
		Title:    title,
		Done:     false,
		Priority: 2,
	}
}

// ValidateTask checks if a task meets the requirements.
// Currently only checks that the title is not empty.
func ValidateTask(t Task) error {
	if strings.TrimSpace(t.Title) == "" {
		return fmt.Errorf("title cannot be empty")
	}
	return nil
}

// String formats the task.
func (t Task) String() string {
	status := "[ ]"
	if t.Done {
		status = "[x]"
	}
	return fmt.Sprintf("%s #%d (p%d): %s", status, t.ID, t.Priority, t.Title)
}

// Complete marks the task as done.
func (t *Task) Complete() {
	t.Done = true
}
GOFILE

# Create main.go
cat > main.go << 'GOFILE'
package main

import (
	"fmt"
	"os"
	"strings"

	"taskmanager/task"
)

func main() {
	if len(os.Args) < 2 {
		fmt.Println("Usage: taskmanager add <title>")
		os.Exit(1)
	}

	title := strings.Join(os.Args[1:], " ")
	t := task.NewTask(1, title)

	if err := task.ValidateTask(t); err != nil {
		fmt.Fprintf(os.Stderr, "Validation failed: %v\n", err)
		os.Exit(1)
	}

	fmt.Printf("Task created: %s\n", t)
}
GOFILE

# Initial commit
git add .
git commit -m "initial commit: task with basic title-not-empty validation"

# Branch A: Stricter title validation + description validation
git checkout -b feature/strict-validation

cat > task/task.go << 'GOFILE'
package task

import (
	"fmt"
	"strings"
	"unicode"
)

// Task represents a to-do item.
type Task struct {
	ID          int
	Title       string
	Description string
	Done        bool
	Priority    int
}

// NewTask creates a task with defaults.
func NewTask(id int, title string) Task {
	return Task{
		ID:       id,
		Title:    title,
		Done:     false,
		Priority: 2,
	}
}

// ValidateTask checks if a task meets the requirements.
// Validates title length, format, and description length.
func ValidateTask(t Task) error {
	// Title validation
	title := strings.TrimSpace(t.Title)
	if title == "" {
		return fmt.Errorf("title cannot be empty")
	}
	if len(title) < 3 {
		return fmt.Errorf("title must be at least 3 characters (got %d)", len(title))
	}
	if len(title) > 200 {
		return fmt.Errorf("title must be at most 200 characters (got %d)", len(title))
	}
	if !unicode.IsUpper(rune(title[0])) {
		return fmt.Errorf("title must start with an uppercase letter")
	}

	// Description validation
	if len(t.Description) > 1000 {
		return fmt.Errorf("description must be at most 1000 characters (got %d)", len(t.Description))
	}

	return nil
}

// String formats the task.
func (t Task) String() string {
	status := "[ ]"
	if t.Done {
		status = "[x]"
	}
	desc := ""
	if t.Description != "" {
		desc = fmt.Sprintf("\n    %s", t.Description)
	}
	return fmt.Sprintf("%s #%d (p%d): %s%s", status, t.ID, t.Priority, t.Title, desc)
}

// Complete marks the task as done.
func (t *Task) Complete() {
	t.Done = true
}
GOFILE

git add .
git commit -m "add strict title validation (min/max length, uppercase) and description validation"

# Branch B: Different title validation + priority validation
git checkout main
git checkout -b feature/comprehensive-validation

cat > task/task.go << 'GOFILE'
package task

import (
	"fmt"
	"strings"
)

// Priority range limits.
const (
	MinPriority = 1
	MaxPriority = 5
)

// Task represents a to-do item.
type Task struct {
	ID          int
	Title       string
	Description string
	Done        bool
	Priority    int
}

// NewTask creates a task with defaults.
func NewTask(id int, title string) Task {
	return Task{
		ID:       id,
		Title:    title,
		Done:     false,
		Priority: 2,
	}
}

// ValidateTask checks if a task meets the requirements.
// Validates title content, prohibited words, and priority range.
func ValidateTask(t Task) error {
	// Title validation
	title := strings.TrimSpace(t.Title)
	if title == "" {
		return fmt.Errorf("title cannot be empty")
	}
	if title == "untitled" || title == "Untitled" {
		return fmt.Errorf("title cannot be 'untitled'")
	}
	if strings.Contains(title, "  ") {
		return fmt.Errorf("title cannot contain consecutive spaces")
	}

	// Priority validation
	if t.Priority < MinPriority || t.Priority > MaxPriority {
		return fmt.Errorf("priority must be between %d and %d (got %d)", MinPriority, MaxPriority, t.Priority)
	}

	// ID validation
	if t.ID <= 0 {
		return fmt.Errorf("task ID must be positive (got %d)", t.ID)
	}

	return nil
}

// String formats the task.
func (t Task) String() string {
	status := "[ ]"
	if t.Done {
		status = "[x]"
	}
	return fmt.Sprintf("%s #%d (p%d): %s", status, t.ID, t.Priority, t.Title)
}

// Complete marks the task as done.
func (t *Task) Complete() {
	t.Done = true
}

// SetPriority sets the task priority after validation.
func (t *Task) SetPriority(p int) error {
	if p < MinPriority || p > MaxPriority {
		return fmt.Errorf("priority must be between %d and %d", MinPriority, MaxPriority)
	}
	t.Priority = p
	return nil
}
GOFILE

git add .
git commit -m "add title content checks, priority validation, and ID validation"

# Merge: attempt to merge feature/comprehensive-validation into feature/strict-validation
git checkout feature/strict-validation
git merge feature/comprehensive-validation || true

echo ""
echo "=============================================="
echo "  Setup Complete!"
echo "=============================================="
echo ""
echo "A merge conflict has been created in: task/task.go"
echo ""
echo "This exercise is about understanding the THREE-WAY MERGE."
echo ""
echo "Both branches modified the ValidateTask function, but"
echo "understanding WHY requires looking at the MERGE BASE"
echo "(the original version before either branch changed it)."
echo ""
echo "The merge base had a simple validation:"
echo "  - Check that title is not empty"
echo ""
echo "Branch A (strict-validation) changed to:"
echo "  - Title min 3 chars, max 200 chars, must start uppercase"
echo "  - Description max 1000 chars"
echo ""
echo "Branch B (comprehensive-validation) changed to:"
echo "  - Title cannot be 'untitled', no consecutive spaces"
echo "  - Priority must be 1-5"
echo "  - ID must be positive"
echo ""
echo "The merge base tells you: both sides KEPT the 'title not empty'"
echo "check and ADDED their own checks. Neither side removed anything."
echo "This means the correct resolution includes ALL checks."
echo ""
echo "To see the merge base:"
echo "  git show \$(git merge-base feature/strict-validation feature/comprehensive-validation):task/task.go"
echo ""
echo "Next steps:"
echo "  1. Open this directory in GoLand:"
echo "     $WORKSPACE"
echo "  2. Follow the exercise README at:"
echo "     $SCRIPT_DIR/README.md"
echo ""

#!/bin/bash
set -e

echo "=============================================="
echo "  Exercise 02: Function Body Conflict"
echo "=============================================="
echo ""

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
WORKSPACE="$SCRIPT_DIR/../../workspace/exercise-02"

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

# Create task/task.go with base version
cat > task/task.go << 'GOFILE'
package task

import "fmt"

// Priority levels for tasks
const (
	PriorityLow    = 1
	PriorityMedium = 2
	PriorityHigh   = 3
)

// Task represents a single to-do item in the task manager.
type Task struct {
	ID       int
	Title    string
	Done     bool
	Priority int
}

// FormatTask returns a human-readable string representation of a task.
func FormatTask(t Task) string {
	status := "[ ]"
	if t.Done {
		status = "[x]"
	}
	return fmt.Sprintf("%s #%d: %s", status, t.ID, t.Title)
}

// NewTask creates a new task with the given title and default values.
func NewTask(id int, title string) Task {
	return Task{
		ID:       id,
		Title:    title,
		Done:     false,
		Priority: PriorityMedium,
	}
}

// Complete marks a task as done.
func Complete(t *Task) {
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
		fmt.Println("Usage: taskmanager <command> [args]")
		os.Exit(1)
	}

	command := strings.ToLower(os.Args[1])

	// Demo tasks
	tasks := []task.Task{
		{ID: 1, Title: "Write documentation", Done: false, Priority: task.PriorityHigh},
		{ID: 2, Title: "Fix login bug", Done: true, Priority: task.PriorityHigh},
		{ID: 3, Title: "Update dependencies", Done: false, Priority: task.PriorityLow},
	}

	switch command {
	case "list":
		for _, t := range tasks {
			fmt.Println(task.FormatTask(t))
		}
	default:
		fmt.Fprintf(os.Stderr, "Unknown command: %s\n", command)
		os.Exit(1)
	}
}
GOFILE

# Initial commit
git add .
git commit -m "initial commit: task manager with basic formatting"

# Branch A: Rewrite FormatTask using fmt.Sprintf with detailed output
git checkout -b feature/detailed-format

cat > task/task.go << 'GOFILE'
package task

import "fmt"

// Priority levels for tasks
const (
	PriorityLow    = 1
	PriorityMedium = 2
	PriorityHigh   = 3
)

// Task represents a single to-do item in the task manager.
type Task struct {
	ID       int
	Title    string
	Done     bool
	Priority int
}

// priorityLabel returns a human-readable label for a priority level.
func priorityLabel(p int) string {
	switch p {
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

// FormatTask returns a human-readable string representation of a task.
// This version provides detailed multi-line output including priority.
func FormatTask(t Task) string {
	status := "PENDING"
	if t.Done {
		status = "COMPLETED"
	}
	return fmt.Sprintf(
		"Task #%d [%s]\n  Title:    %s\n  Priority: %s\n  Status:   %s",
		t.ID,
		priorityLabel(t.Priority),
		t.Title,
		priorityLabel(t.Priority),
		status,
	)
}

// NewTask creates a new task with the given title and default values.
func NewTask(id int, title string) Task {
	return Task{
		ID:       id,
		Title:    title,
		Done:     false,
		Priority: PriorityMedium,
	}
}

// Complete marks a task as done.
func Complete(t *Task) {
	t.Done = true
}
GOFILE

git add .
git commit -m "rewrite FormatTask with detailed multi-line output"

# Branch B: Rewrite FormatTask using strings.Builder with colored output
git checkout main
git checkout -b feature/colored-format

cat > task/task.go << 'GOFILE'
package task

import (
	"fmt"
	"strings"
)

// Priority levels for tasks
const (
	PriorityLow    = 1
	PriorityMedium = 2
	PriorityHigh   = 3
)

// ANSI color codes for terminal output
const (
	ColorReset  = "\033[0m"
	ColorRed    = "\033[31m"
	ColorGreen  = "\033[32m"
	ColorYellow = "\033[33m"
	ColorBlue   = "\033[34m"
)

// Task represents a single to-do item in the task manager.
type Task struct {
	ID       int
	Title    string
	Done     bool
	Priority int
}

// priorityColor returns the ANSI color code for a priority level.
func priorityColor(p int) string {
	switch p {
	case PriorityLow:
		return ColorBlue
	case PriorityMedium:
		return ColorYellow
	case PriorityHigh:
		return ColorRed
	default:
		return ColorReset
	}
}

// FormatTask returns a human-readable string representation of a task.
// This version uses a strings.Builder for efficient colored terminal output.
func FormatTask(t Task) string {
	var b strings.Builder

	// Status indicator with color
	if t.Done {
		b.WriteString(ColorGreen)
		b.WriteString("[DONE] ")
	} else {
		b.WriteString(ColorYellow)
		b.WriteString("[TODO] ")
	}

	// Task ID
	b.WriteString(fmt.Sprintf("#%-4d ", t.ID))

	// Priority indicator
	color := priorityColor(t.Priority)
	b.WriteString(color)
	switch t.Priority {
	case PriorityHigh:
		b.WriteString("!!! ")
	case PriorityMedium:
		b.WriteString(" !  ")
	case PriorityLow:
		b.WriteString(" .  ")
	}

	// Title
	b.WriteString(ColorReset)
	b.WriteString(t.Title)

	return b.String()
}

// NewTask creates a new task with the given title and default values.
func NewTask(id int, title string) Task {
	return Task{
		ID:       id,
		Title:    title,
		Done:     false,
		Priority: PriorityMedium,
	}
}

// Complete marks a task as done.
func Complete(t *Task) {
	t.Done = true
}
GOFILE

git add .
git commit -m "rewrite FormatTask with colored terminal output using strings.Builder"

# Merge feature/colored-format into feature/detailed-format
git checkout feature/detailed-format
git merge feature/colored-format || true

echo ""
echo "=============================================="
echo "  Setup Complete!"
echo "=============================================="
echo ""
echo "A merge conflict has been created in: task/task.go"
echo ""
echo "The conflict is in the FormatTask function -- two entirely"
echo "different implementations of the same function."
echo ""
echo "Next steps:"
echo "  1. Open this directory in GoLand:"
echo "     $WORKSPACE"
echo "  2. Follow the exercise README at:"
echo "     $SCRIPT_DIR/README.md"
echo ""

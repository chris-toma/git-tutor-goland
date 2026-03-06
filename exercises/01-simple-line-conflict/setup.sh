#!/bin/bash
set -e

echo "=============================================="
echo "  Exercise 01: Simple Line Conflict"
echo "=============================================="
echo ""

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
WORKSPACE="$SCRIPT_DIR/../../workspace/exercise-01"

# Clean up any existing workspace
if [ -d "$WORKSPACE" ]; then
    echo "Removing existing workspace..."
    rm -rf "$WORKSPACE"
fi

# Create workspace directory
mkdir -p "$WORKSPACE"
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

# Create main.go with base version
cat > main.go << 'GOFILE'
package main

import (
	"fmt"
	"os"
	"strings"
)

const AppVersion = "1.0.0"
const AppName = "TaskManager"

func main() {
	if len(os.Args) < 2 {
		printUsage()
		os.Exit(1)
	}

	command := strings.ToLower(os.Args[1])

	switch command {
	case "version":
		fmt.Printf("%s v%s\n", AppName, AppVersion)
	case "help":
		printUsage()
	case "add":
		if len(os.Args) < 3 {
			fmt.Fprintln(os.Stderr, "Error: task title is required")
			os.Exit(1)
		}
		title := strings.Join(os.Args[2:], " ")
		fmt.Printf("Added task: %s\n", title)
	case "list":
		fmt.Println("Listing all tasks...")
		fmt.Println("  (no tasks yet)")
	default:
		fmt.Fprintf(os.Stderr, "Unknown command: %s\n", command)
		printUsage()
		os.Exit(1)
	}
}

func printUsage() {
	fmt.Printf("Usage: %s <command> [arguments]\n", AppName)
	fmt.Println()
	fmt.Println("Commands:")
	fmt.Println("  add <title>    Add a new task")
	fmt.Println("  list           List all tasks")
	fmt.Println("  version        Show version information")
	fmt.Println("  help           Show this help message")
}
GOFILE

# Initial commit
git add .
git commit -m "initial commit: base task manager app"

# Create and setup feature/update-branding branch
git checkout -b feature/update-branding

cat > main.go << 'GOFILE'
package main

import (
	"fmt"
	"os"
	"strings"
)

const AppVersion = "2.0.0"
const AppName = "TaskManager Pro"

func main() {
	if len(os.Args) < 2 {
		printUsage()
		os.Exit(1)
	}

	command := strings.ToLower(os.Args[1])

	switch command {
	case "version":
		fmt.Printf("%s v%s\n", AppName, AppVersion)
	case "help":
		printUsage()
	case "add":
		if len(os.Args) < 3 {
			fmt.Fprintln(os.Stderr, "Error: task title is required")
			os.Exit(1)
		}
		title := strings.Join(os.Args[2:], " ")
		fmt.Printf("Added task: %s\n", title)
	case "list":
		fmt.Println("Listing all tasks...")
		fmt.Println("  (no tasks yet)")
	default:
		fmt.Fprintf(os.Stderr, "Unknown command: %s\n", command)
		printUsage()
		os.Exit(1)
	}
}

func printUsage() {
	fmt.Printf("Usage: %s <command> [arguments]\n", AppName)
	fmt.Println()
	fmt.Println("Commands:")
	fmt.Println("  add <title>    Add a new task")
	fmt.Println("  list           List all tasks")
	fmt.Println("  version        Show version information")
	fmt.Println("  help           Show this help message")
}
GOFILE

git add .
git commit -m "update branding to TaskManager Pro v2.0.0"

# Go back to main and create feature/update-version branch
git checkout main
git checkout -b feature/update-version

cat > main.go << 'GOFILE'
package main

import (
	"fmt"
	"os"
	"strings"
)

const AppVersion = "1.5.0"
const AppName = "TaskManager Plus"

func main() {
	if len(os.Args) < 2 {
		printUsage()
		os.Exit(1)
	}

	command := strings.ToLower(os.Args[1])

	switch command {
	case "version":
		fmt.Printf("%s v%s\n", AppName, AppVersion)
	case "help":
		printUsage()
	case "add":
		if len(os.Args) < 3 {
			fmt.Fprintln(os.Stderr, "Error: task title is required")
			os.Exit(1)
		}
		title := strings.Join(os.Args[2:], " ")
		fmt.Printf("Added task: %s\n", title)
	case "list":
		fmt.Println("Listing all tasks...")
		fmt.Println("  (no tasks yet)")
	default:
		fmt.Fprintf(os.Stderr, "Unknown command: %s\n", command)
		printUsage()
		os.Exit(1)
	}
}

func printUsage() {
	fmt.Printf("Usage: %s <command> [arguments]\n", AppName)
	fmt.Println()
	fmt.Println("Commands:")
	fmt.Println("  add <title>    Add a new task")
	fmt.Println("  list           List all tasks")
	fmt.Println("  version        Show version information")
	fmt.Println("  help           Show this help message")
}
GOFILE

git add .
git commit -m "update branding to TaskManager Plus v1.5.0"

# Switch to feature/update-branding and merge feature/update-version into it
git checkout feature/update-branding
git merge feature/update-version || true

echo ""
echo "=============================================="
echo "  Setup Complete!"
echo "=============================================="
echo ""
echo "A merge conflict has been created in: main.go"
echo ""
echo "Next steps:"
echo "  1. Open this directory in GoLand:"
echo "     $WORKSPACE"
echo "  2. Follow the exercise README at:"
echo "     $SCRIPT_DIR/README.md"
echo ""
echo "The conflict is between two different branding updates."
echo "GoLand will detect the conflict automatically when you open the project."
echo ""

#!/bin/bash
set -e

echo "=============================================="
echo "  Exercise 06: Multiple Hunks in One File"
echo "=============================================="
echo ""

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
WORKSPACE="$SCRIPT_DIR/../../workspace/exercise-06"

# Clean up any existing workspace
if [ -d "$WORKSPACE" ]; then
    echo "Removing existing workspace..."
    rm -rf "$WORKSPACE"
fi

# Create workspace directory
mkdir -p "$WORKSPACE/cmd"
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

# Create cmd/cli.go with base version
cat > cmd/cli.go << 'GOFILE'
package cmd

import (
	"fmt"
	"os"
	"strings"
)

// Command represents a parsed CLI command with its arguments.
type Command struct {
	Name string
	Args []string
}

// parseArgs parses the command-line arguments into a Command struct.
// It expects at least one argument (the command name).
func parseArgs(args []string) (Command, error) {
	if len(args) < 2 {
		return Command{}, fmt.Errorf("no command specified")
	}

	return Command{
		Name: strings.ToLower(args[1]),
		Args: args[2:],
	}, nil
}

// printHelp displays the help message with available commands.
func printHelp() {
	fmt.Println("TaskManager - A simple task management CLI")
	fmt.Println()
	fmt.Println("Usage:")
	fmt.Println("  taskmanager <command> [arguments]")
	fmt.Println()
	fmt.Println("Commands:")
	fmt.Println("  add <title>     Add a new task")
	fmt.Println("  list            List all tasks")
	fmt.Println("  done <id>       Mark a task as completed")
	fmt.Println("  delete <id>     Delete a task")
	fmt.Println("  help            Show this help message")
	fmt.Println("  version         Show version information")
}

// printVersion displays the current version of the application.
func printVersion() {
	fmt.Println("TaskManager v1.0.0")
	fmt.Println("Built with Go")
}

// executeCommand runs the given command and returns an error if it fails.
func executeCommand(cmd Command) error {
	switch cmd.Name {
	case "add":
		if len(cmd.Args) == 0 {
			return fmt.Errorf("add requires a task title")
		}
		title := strings.Join(cmd.Args, " ")
		fmt.Printf("Adding task: %s\n", title)
		return nil

	case "list":
		fmt.Println("Listing all tasks...")
		return nil

	case "done":
		if len(cmd.Args) == 0 {
			return fmt.Errorf("done requires a task ID")
		}
		fmt.Printf("Marking task %s as done\n", cmd.Args[0])
		return nil

	case "delete":
		if len(cmd.Args) == 0 {
			return fmt.Errorf("delete requires a task ID")
		}
		fmt.Printf("Deleting task %s\n", cmd.Args[0])
		return nil

	case "help":
		printHelp()
		return nil

	case "version":
		printVersion()
		return nil

	default:
		return fmt.Errorf("unknown command: %s", cmd.Name)
	}
}

// Run is the main entry point for the CLI application.
func Run() {
	cmd, err := parseArgs(os.Args)
	if err != nil {
		fmt.Fprintf(os.Stderr, "Error: %v\n", err)
		printHelp()
		os.Exit(1)
	}

	if err := executeCommand(cmd); err != nil {
		fmt.Fprintf(os.Stderr, "Error: %v\n", err)
		os.Exit(1)
	}
}
GOFILE

# Create main.go
cat > main.go << 'GOFILE'
package main

import "taskmanager/cmd"

func main() {
	cmd.Run()
}
GOFILE

# Initial commit
git add .
git commit -m "initial commit: CLI command handler"

# Branch A: Add flag support (--verbose, --format)
git checkout -b feature/flag-support

cat > cmd/cli.go << 'GOFILE'
package cmd

import (
	"fmt"
	"os"
	"strings"
)

// Command represents a parsed CLI command with its arguments and flags.
type Command struct {
	Name    string
	Args    []string
	Verbose bool
	Format  string
}

// parseArgs parses the command-line arguments into a Command struct.
// It supports flags: --verbose (or -v) and --format=<fmt> (or -f <fmt>).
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
	cmd.Args = positional[1:]
	return cmd, nil
}

// printHelp displays the help message with available commands and flags.
func printHelp() {
	fmt.Println("TaskManager - A simple task management CLI")
	fmt.Println()
	fmt.Println("Usage:")
	fmt.Println("  taskmanager [flags] <command> [arguments]")
	fmt.Println()
	fmt.Println("Commands:")
	fmt.Println("  add <title>     Add a new task")
	fmt.Println("  list            List all tasks")
	fmt.Println("  done <id>       Mark a task as completed")
	fmt.Println("  delete <id>     Delete a task")
	fmt.Println("  help            Show this help message")
	fmt.Println("  version         Show version information")
	fmt.Println()
	fmt.Println("Flags:")
	fmt.Println("  -v, --verbose          Enable verbose output")
	fmt.Println("  -f, --format <format>  Output format: text, json, csv")
}

// printVersion displays the current version of the application.
func printVersion() {
	fmt.Println("TaskManager v1.0.0")
	fmt.Println("Built with Go")
}

// executeCommand runs the given command and returns an error if it fails.
func executeCommand(cmd Command) error {
	if cmd.Verbose {
		fmt.Printf("[verbose] Executing command: %s (format: %s)\n", cmd.Name, cmd.Format)
	}

	switch cmd.Name {
	case "add":
		if len(cmd.Args) == 0 {
			return fmt.Errorf("add requires a task title")
		}
		title := strings.Join(cmd.Args, " ")
		fmt.Printf("Adding task: %s\n", title)
		if cmd.Verbose {
			fmt.Printf("[verbose] Task will be saved in %s format\n", cmd.Format)
		}
		return nil

	case "list":
		fmt.Printf("Listing all tasks (format: %s)...\n", cmd.Format)
		return nil

	case "done":
		if len(cmd.Args) == 0 {
			return fmt.Errorf("done requires a task ID")
		}
		fmt.Printf("Marking task %s as done\n", cmd.Args[0])
		return nil

	case "delete":
		if len(cmd.Args) == 0 {
			return fmt.Errorf("delete requires a task ID")
		}
		fmt.Printf("Deleting task %s\n", cmd.Args[0])
		return nil

	case "help":
		printHelp()
		return nil

	case "version":
		printVersion()
		return nil

	default:
		return fmt.Errorf("unknown command: %s", cmd.Name)
	}
}

// Run is the main entry point for the CLI application.
func Run() {
	cmd, err := parseArgs(os.Args)
	if err != nil {
		fmt.Fprintf(os.Stderr, "Error: %v\n", err)
		printHelp()
		os.Exit(1)
	}

	if err := executeCommand(cmd); err != nil {
		fmt.Fprintf(os.Stderr, "Error: %v\n", err)
		os.Exit(1)
	}
}
GOFILE

git add .
git commit -m "add flag support (--verbose, --format) to CLI"

# Branch B: Add subcommand support (task add, task list, etc.)
git checkout main
git checkout -b feature/subcommands

cat > cmd/cli.go << 'GOFILE'
package cmd

import (
	"fmt"
	"os"
	"strings"
)

// Command represents a parsed CLI command with its arguments.
type Command struct {
	Name       string
	SubCommand string
	Args       []string
}

// parseArgs parses the command-line arguments into a Command struct.
// It supports subcommands: taskmanager task add, taskmanager task list, etc.
func parseArgs(args []string) (Command, error) {
	if len(args) < 2 {
		return Command{}, fmt.Errorf("no command specified")
	}

	cmd := Command{
		Name: strings.ToLower(args[1]),
	}

	// Check for subcommands
	if len(args) >= 3 && !strings.HasPrefix(args[2], "-") {
		switch cmd.Name {
		case "task", "config", "export":
			cmd.SubCommand = strings.ToLower(args[2])
			cmd.Args = args[3:]
			return cmd, nil
		}
	}

	cmd.Args = args[2:]
	return cmd, nil
}

// printHelp displays the help message with available commands and subcommands.
func printHelp() {
	fmt.Println("TaskManager - A simple task management CLI")
	fmt.Println()
	fmt.Println("Usage:")
	fmt.Println("  taskmanager <command> [subcommand] [arguments]")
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
}

// printVersion displays the current version of the application.
func printVersion() {
	fmt.Println("TaskManager v1.0.0")
	fmt.Println("Built with Go")
}

// executeCommand runs the given command and returns an error if it fails.
func executeCommand(cmd Command) error {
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
		return fmt.Errorf("unknown command: %s (try 'help' for available commands)", cmd.Name)
	}
}

// executeTaskCommand handles task-related subcommands.
func executeTaskCommand(cmd Command) error {
	switch cmd.SubCommand {
	case "add":
		if len(cmd.Args) == 0 {
			return fmt.Errorf("task add requires a title")
		}
		title := strings.Join(cmd.Args, " ")
		fmt.Printf("Adding task: %s\n", title)
		return nil

	case "list":
		fmt.Println("Listing all tasks...")
		return nil

	case "done":
		if len(cmd.Args) == 0 {
			return fmt.Errorf("task done requires a task ID")
		}
		fmt.Printf("Marking task %s as done\n", cmd.Args[0])
		return nil

	case "delete":
		if len(cmd.Args) == 0 {
			return fmt.Errorf("task delete requires a task ID")
		}
		fmt.Printf("Deleting task %s\n", cmd.Args[0])
		return nil

	default:
		return fmt.Errorf("unknown task subcommand: %s", cmd.SubCommand)
	}
}

// executeConfigCommand handles configuration subcommands.
func executeConfigCommand(cmd Command) error {
	switch cmd.SubCommand {
	case "show":
		fmt.Println("Current configuration:")
		fmt.Println("  storage: file")
		fmt.Println("  format: text")
		return nil

	case "set":
		if len(cmd.Args) < 2 {
			return fmt.Errorf("config set requires a key and value")
		}
		fmt.Printf("Setting %s = %s\n", cmd.Args[0], cmd.Args[1])
		return nil

	default:
		return fmt.Errorf("unknown config subcommand: %s", cmd.SubCommand)
	}
}

// executeExportCommand handles export subcommands.
func executeExportCommand(cmd Command) error {
	switch cmd.SubCommand {
	case "json":
		fmt.Println("Exporting tasks as JSON...")
		return nil

	case "csv":
		fmt.Println("Exporting tasks as CSV...")
		return nil

	default:
		return fmt.Errorf("unknown export format: %s (supported: json, csv)", cmd.SubCommand)
	}
}

// Run is the main entry point for the CLI application.
func Run() {
	cmd, err := parseArgs(os.Args)
	if err != nil {
		fmt.Fprintf(os.Stderr, "Error: %v\n", err)
		printHelp()
		os.Exit(1)
	}

	if err := executeCommand(cmd); err != nil {
		fmt.Fprintf(os.Stderr, "Error: %v\n", err)
		os.Exit(1)
	}
}
GOFILE

git add .
git commit -m "add subcommand support (task, config, export) to CLI"

# Merge: attempt to merge feature/subcommands into feature/flag-support
git checkout feature/flag-support
git merge feature/subcommands || true

echo ""
echo "=============================================="
echo "  Setup Complete!"
echo "=============================================="
echo ""
echo "A merge conflict has been created in: cmd/cli.go"
echo ""
echo "There are MULTIPLE conflict hunks in the same file:"
echo "  1. parseArgs() -- flags vs subcommands"
echo "  2. printHelp() -- different help text"
echo "  3. executeCommand() -- different command dispatch"
echo "  4. The Command struct -- different fields"
echo ""
echo "Next steps:"
echo "  1. Open this directory in GoLand:"
echo "     $WORKSPACE"
echo "  2. Follow the exercise README at:"
echo "     $SCRIPT_DIR/README.md"
echo ""
echo "Use F7/Shift+F7 to navigate between conflict hunks."
echo ""

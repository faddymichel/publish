# Shaikh Faddy's Command-Line AI Engineer: Git-Based Undo/Redo System

This document outlines the robust undo/redo system used to track file modifications done by the AI using Git's version control capabilities.

## Overview

To ensure reliability and safety, every modification (which may involve one or more files based on user selection and instruction) is recorded as a unique Git commit. This approach provides a seamless way to undo or redo changes by traversing the commit history.

## Git Workflow

Every session starts by ensuring a repository exists, and every modification is recorded as a unique commit. This allows for traversing history to roll back or re-apply changes safely.

### Commands

#### 1. Initialize Repository

Before any edits are tracked, the project directory must be a Git repository. This command sets up the necessary internal structure if it's not already present.

```sh
git init
```

#### 2. Commit Edits

After files are modified, changes are staged and committed. This creates a snapshot of the files, marking a point in history that can be returned to later.

```sh
git add <files> && git commit -m "@shfaddy/engineer: edits"
```

#### 3. Get Commit ID

Retrieves the unique hash of the most recent commit. It is used to track the current state of the files and manage the undo/redo stack.

```sh
git rev-parse HEAD
```

#### 4. Undo (Revert)

To undo the last edit, a revert is performed on the most recent commit. This creates a new commit that applies the inverse of the changes, effectively restoring the files to their previous state without deleting history.

```sh
git revert HEAD --no-edit
```

#### 5. Redo (Revert the Revert)

Because an undo is itself a commit, redoing an action is achieved by reverting the "undo" commit. This re-applies the original changes back onto the files.

```sh
git revert HEAD --no-edit
```

### Multi-Step Undo/Redo

Navigating multiple steps is straightforward:
- **To undo multiple steps:** Execute the undo command (`git revert HEAD --no-edit`) multiple times. Each execution moves one step back in the effective history by adding a new revert commit.
- **To redo multiple steps:** Similarly, execute the redo command multiple times to revert the revert commits sequentially.

This ensures that the entire history is preserved and linear, allowing for reliable traversal through all states.

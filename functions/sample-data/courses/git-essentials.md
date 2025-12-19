# Session 1: Getting Started with Git

Git is a distributed version control system that tracks changes in your code and enables collaboration.

## What is Version Control?

Imagine you're writing a document and want to:
- Save different versions
- Go back to a previous version if something breaks
- Work with others without overwriting each other's work

That's exactly what Git does for code!

## Installing Git

**Mac**: `brew install git`
**Ubuntu**: `sudo apt install git`
**Windows**: Download from git-scm.com

## Initial Setup

```bash
# Set your identity
git config --global user.name "Your Name"
git config --global user.email "your@email.com"
```

## Creating Your First Repository

```bash
# Create a new project folder
mkdir my-project
cd my-project

# Initialize Git
git init

# Check status
git status
```

You now have a Git repository! The `.git` folder contains all version history.

### Question: Initializing Git

What command creates a new Git repository in the current folder?

- `git new`
- `git create`
- **`git init`** (correct)
- `git start`

---

# Session 2: Commits and History

A **commit** is a snapshot of your code at a specific point in time.

## The Git Workflow

1. **Working Directory**: Where you edit files
2. **Staging Area**: Where you prepare changes for commit
3. **Repository**: Where commits are stored permanently

## Making Your First Commit

```bash
# Create a file
echo "Hello, Git!" > README.md

# Stage the file (add to staging area)
git add README.md

# Commit with a message
git commit -m "Add README file"
```

## Viewing History

```bash
# See commit history
git log

# Compact view
git log --oneline

# See what changed in a commit
git show <commit-hash>
```

## Common Commands

```bash
# Stage all changes
git add .

# See what's staged
git status

# See differences
git diff

# Undo staging
git reset HEAD <file>
```

### Question: Staging Files

What command stages all changed files for commit?

- `git commit -a`
- `git stage .`
- **`git add .`** (correct)
- `git push .`

---

# Session 3: Branches and Merging

Branches let you work on features in isolation without affecting the main code.

## Why Branches?

- Work on new features without breaking main code
- Experiment safely
- Collaborate without conflicts

## Branch Commands

```bash
# List branches
git branch

# Create a new branch
git branch feature-login

# Switch to a branch
git checkout feature-login

# Create and switch in one command
git checkout -b feature-signup

# Modern alternative
git switch feature-login
git switch -c new-feature
```

## Merging Branches

```bash
# Switch to main branch
git checkout main

# Merge feature branch into main
git merge feature-login
```

## Handling Conflicts

When Git can't auto-merge, you'll see conflict markers:

```
<<<<<<< HEAD
Your changes
=======
Their changes
>>>>>>> feature-branch
```

Edit the file to resolve, then:

```bash
git add <resolved-file>
git commit -m "Resolve merge conflict"
```

### Question: Creating Branches

What command creates a new branch AND switches to it?

- `git branch -new feature`
- `git create feature`
- **`git checkout -b feature`** (correct)
- `git switch feature`

---

# Final Exam

## Question 1
What does `git status` show you?

- Commit history
- **Current state of working directory and staging area** (correct)
- Remote repository URL
- Branch differences

## Question 2
What is the staging area used for?

- Storing remote branches
- **Preparing changes before committing** (correct)
- Running tests
- Deploying code

## Question 3
How do you save changes with a message?

- `git save -m "message"`
- `git push -m "message"`
- **`git commit -m "message"`** (correct)
- `git add -m "message"`

## Question 4
What command combines changes from another branch?

- `git combine`
- `git join`
- **`git merge`** (correct)
- `git unite`

# IntelliJ CLI Opener

A simple shell script to open IntelliJ IDEA projects from the command line, with automatic logging and log management.

## ✨ Features

- Opens IntelliJ IDEA projects directly from the CLI
- Requires the target directory to be a **Git repository** (must contain a `.git` folder)
- Creates an `idea_logs/` folder in the project root if it doesn’t exist
- Redirects IntelliJ’s standard output and error streams into timestamped log files:
  - `idea_stdout_<timestamp>.log`
  - `idea_error_<timestamp>.log`
- Archives old logs into `idea_logs/archive/YYYY-MM-DD/`
- Automatically deletes archives older than **4 days**
- Ensures `idea_logs/` is ignored in `.gitignore`

---

## 🚀 Setup

1. **Copy the script** into your `~/bin` directory:

   ```bash
   cp idea.sh ~/bin/idea.sh
   ```

2. **Make it executable**:

   ```bash
   chmod +x ~/bin/idea.sh
   ```

3. **Add a new section to your `~/.zshrc`:

   ```zsh
    idea() {
      ~/bin/idea.sh "$@"
      cd "$(realpath "$1")" || echo "Failed to cd into $1"
    }
   ```

---

## 🖥 Usage

From inside a Git project:

```bash
idea .
```

Or specify a project path:

```bash
idea ~/projects/my-app
```

---

## 📂 Log Management

- Logs are written to:

  ```
  <project-root>/idea_logs/idea_stdout_<timestamp>.log
  <project-root>/idea_logs/idea_error_<timestamp>.log
  ```

- Old logs are automatically moved into:

  ```
  <project-root>/idea_logs/archive/YYYY-MM-DD/
  ```

- Archives older than **4 days** are automatically deleted.

- The script ensures `idea_logs/` is added to `.gitignore` so logs are never committed.

---

## ⚠️ Notes

- This script references IntelliJ directly at:

  ```
  /Applications/IntelliJ IDEA.app/Contents/MacOS/idea
  ```

  If your IntelliJ is installed elsewhere, update the path in the script.

- If you already have an `idea` command installed (e.g., via JetBrains Toolbox or Homebrew), make sure your `~/bin` comes **before** or **after** in your PATH depending on which one you want to use.

---

## ✅ Example Run

```bash
idea .
```

Output:

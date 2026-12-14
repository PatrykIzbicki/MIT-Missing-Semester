# Lecture 1: Course Overview + Introduction to the Shell

> **Course:** MIT — *The Missing Semester of Your CS Education (2026 Edition)*  
> **Source:** `https://missing.csail.mit.edu/2026/course-shell/`

---

## 1. What is the Shell & Why Care?

While graphical (GUI), voice, or AR/VR interfaces cover ~80% of common tasks, they restrict you to buttons and actions someone else programmed. **The Shell** is a textual interface that gives you full control over your computer, letting you run programs, inspect semi-structured output, and combine tools creatively to automate complex workflows.

- **Terminal:** The visual application window displaying text and capturing keyboard input (e.g., Windows Terminal, GNOME Terminal, macOS Terminal).
- **Shell:** The program running inside the terminal that interprets commands — most commonly **Bash** (`Bourne Again SHell`), as well as ergonomic alternatives like `zsh` or `fish`.
- **Prompt:** Text like `missing:~$` showing machine name (`missing`), current working directory (`~` = home), and privilege level (`$` = regular user, `#` = root).

---

## 2. Navigation & `$PATH`

The shell parses commands by splitting input on whitespace: the first word is the program name, and subsequent words are arguments. Use quotes (`"My Photos"`) or backslash escaping (`My\ Photos`) for arguments containing spaces.

- **Built-in vs. External Programs:** Commands like `cd` are built directly into the shell (`which cd` returns nothing), while programs like `date` or `echo` live in directories listed in the `$PATH` environment variable (separated by `:`).
- **Paths:**
  - **Absolute paths** start at the filesystem root `/` (e.g., `/usr/bin`).
  - **Relative paths** start from your current working directory (`pwd` or `echo $PWD`).
  - **Special directory components:** `.` (current directory) and `..` (parent directory).

| Command | Purpose | Modern Alternative |
| :--- | :--- | :--- |
| `man <cmd>` / `--help` | Read the manual or quick help for a command | `tldr` (practical examples) |
| `cd <path>` | Change directory (`<Tab>` auto-completes paths) | `zoxide` (`z` jumps to frequent paths) |
| `pwd` | Print current working directory | `echo $PWD` |
| `which <cmd>` | Show full path of an executable in `$PATH` | — |
| `ls <dir>` | List directory contents | `eza` |

---

## 3. Essential Text & File Processing Tools

| Tool | Function | Example |
| :--- | :--- | :--- |
| `cat` | Print file contents (`bat` adds syntax highlighting) | `cat file.txt` |
| `sort` / `uniq` | Sort lines / remove consecutive duplicate lines | `sort file.txt \| uniq -c` |
| `head` / `tail` | Print first or last lines of a file | `tail -n 20 app.log` |
| `grep` | Search lines matching a regex pattern (`-r` recursive; modern: `ripgrep` / `rg`) | `grep -r "TODO" .` |
| `sed` | Programmatic stream editor (`-i` edits file inline) | `sed -i 's/old/new/g' file` |
| `find` | Recursively search files by metadata or execute commands (modern: `fd`) | `find ~ -type f -size +100M` |
| `awk` | Pattern scanning and column-based data processing language | `awk '{print $2}' data.txt` |

### `find` Examples
```bash
# Find ZIP files in Downloads older than 30 days
find ~/Downloads -type f -name "*.zip" -mtime +30

# Find files larger than 100MB and list details ({} = matched file, \; = end command)
find ~ -type f -size +100M -exec ls -lh {} \;

# Find Python files containing "TODO"
find . -name "*.py" -exec grep -l "TODO" {} \;
```

### Combining Tools with Pipes (SSH Log Analysis Example)
```bash
ssh myserver 'journalctl -u sshd -b-1 | grep "Disconnected from"' \
  | sed -E 's/.*Disconnected from .* user (.*) [^ ]+ port.*/\1/' \
  | sort | uniq -c \
  | sort -nk1,1 | tail -n10 \
  | awk '{print $2}' | paste -sd,
```

---

## 4. Redirection, Conditionals & Loops in Bash

### Streams & Redirection
- `cmd1 | cmd2` — **Pipe:** passes `stdout` of `cmd1` as `stdin` to `cmd2`.
- `cmd > file` — Redirects `stdout` to `file` (overwrites); `>>` appends.
- `cmd < file` — Reads `stdin` from `file`.
- `cmd | tee file` — Prints output to terminal **and** writes it to `file` simultaneously.

### Conditionals (`if` / `test`)
`if` checks whether a command exits with status `0` (success). Commonly paired with `test` (`[ ... ]`) or Bash's safer `[[ ... ]]`:
```bash
if [[ -f "notes.txt" ]]; then
    echo "File exists"
else
    echo "File not found"
fi
```

### Loops (`while` & `for`)
```bash
# while loop: runs as long as condition succeeds
while command1; do command2; done

# for loop with command substitution $()
for i in $(seq 1 10); do
    echo "Iteration $i"
done
```

---

## 5. Shell Scripting (`.sh`)

Instead of typing long sequences repeatedly in the terminal, save them in `.sh` scripts starting with a shebang (`#!/bin/bash`) and strict error-handling flags (`set -euo pipefail`):

```bash
#!/bin/bash
set -euo pipefail

# Start CPU stress in background and save its PID ($!)
stress --cpu 8 &
STRESS_PID=$!

LOGFILE="test_runs_$(date +%s).log"
echo "Logging to $LOGFILE"

RUN=1
# Redirect both stdout and stderr (2>&1) to LOGFILE until test fails
while cargo test my_test > "$LOGFILE" 2>&1; do
    echo "Run $RUN passed"
    ((RUN++))
done

kill $STRESS_PID
echo "Test failed on run $RUN"
tail -n 20 "$LOGFILE"
```

---

## 6. Exercises (Lecture 1 — 2026)

1. [ ] **Inspect `ls -l`:** What does the `-l` flag to `ls` do? Run `ls -l /` and examine the output. What do the first 10 characters of each line mean? *(Hint: `man ls`)*
2. [ ] **Globs & Pattern Matching:** In `find ~/Downloads -type f -name "*.zip" -mtime +30`, `*.zip` is a "glob". What is a glob? Create a test directory and experiment with `ls *.txt`, `ls file?.txt`, and `ls {a,b,c}.txt`.
3. [ ] **Quoting:** What's the difference between `'single quotes'`, `"double quotes"`, and `$'ANSI quotes'`? Write a command that echoes a string containing a literal `$`, a `!`, and a newline character.
4. [ ] **Standard Streams (`0`, `1`, `2`):** Run `ls /nonexistent /tmp` and redirect `stdout` to one file and `stderr` to another. How do you redirect both to the same file?
5. [ ] **Exit Status (`$?`, `&&`, `||`):** Write a one-liner that creates `/tmp/mydir` only if it doesn't already exist.
6. [ ] **Built-in `cd`:** Why does `cd` have to be built into the shell itself rather than being a standalone program? *(Hint: think about parent vs. child processes.)*
7. [ ] **File Existence Script:** Write a script that takes a filename as an argument (`$1`) and checks whether it exists using `test -f` or `[ -f ... ]`, printing different messages accordingly.
8. [ ] **Executable Permissions (`chmod`):** Save the previous script to `check.sh` and try running `./check.sh somefile`. Then run `chmod +x check.sh` and try again. Why is this step necessary?
9. [ ] **Debugging Scripts (`set -x`):** What happens if you add `-x` to the `set` flags in a script? Try it on a simple script and observe the output.
10. [ ] **Command Substitution:** Write a command that copies a file to a backup with today's date in the filename (e.g., `notes.txt` $\rightarrow$ `notes_2026-01-12.txt`). *(Hint: `$(date +%Y-%m-%d)`)*
11. [ ] **Script Arguments (`$1` / `$@`):** Modify the flaky test script from the lecture to accept the test command as an argument instead of hard-coding `cargo test my_test`.
12. [ ] **Pipelines (`find`, `sort`, `uniq`):** Use pipes to find the 5 most common file extensions in your home directory.
13. [ ] **`xargs` & Filenames with Spaces:** Use `find` and `xargs` together (not `find -exec`) to find all `.sh` files in a directory and count the lines in each with `wc -l`. Bonus: handle filenames with spaces (`-print0` and `-0`).
14. [ ] **`curl` + `grep`:** Fetch `https://missing.csail.mit.edu/` with `curl -s` and pipe it to `grep` to count how many lectures are listed.
15. [ ] **JSON Processing with `jq`:** Fetch `https://microsoftedge.github.io/Demos/json-dummy-data/64KB.json` with `curl` and use `jq` to extract the names of people whose version is greater than 6.
16. [ ] **Column Filtering with `awk`:** Write an `awk` command that prints only lines where the second column is greater than 100, and swaps the first and third columns. Test with: `printf 'a 50 x\nb 150 y\nc 200 z\n'`
17. [ ] **Dissecting Pipelines & Shell History:** Break down every step of the SSH log pipeline from the lecture, then build a similar pipeline to find your most-used shell commands from `~/.bash_history` (or `~/.zsh_history`).
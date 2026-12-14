# Lecture 1: Course Overview & The Shell — Solutions

### Exercise 1
```bash
ls -l /
```
The first character indicates the file type (`d` for directory, `l` for symlink, `-` for regular file). The remaining 9 characters represent read (`r`), write (`w`), and execute (`x`) permissions in groups of three for the owner, group, and others.

### Exercise 2
```bash
mkdir glob_test && cd glob_test
touch a.txt b.txt c.txt ab.txt file1.txt file10.txt
ls *.txt       # Matches all .txt files
ls file?.txt   # Matches file1.txt, excludes file10.txt
ls {a,b,c}.txt # Expands to a.txt b.txt c.txt
```

### Exercise 3
- `'...'` preserves the literal value of every character.
- `"..."` expands variables (`$VAR`) and command substitutions (`$(...)`), but keeps escape sequences like `\n` literal.
- `$'...'` interprets backslash escape sequences like `\n` and `\t` without variable expansion.

```bash
echo $'$!\n'
```

### Exercise 4
```bash
# Separate stdout and stderr
ls /nonexistent /tmp > out.txt 2> err.txt

# Combine stdout and stderr into a single file
ls /nonexistent /tmp > all.txt 2>&1
```

### Exercise 5
```bash
[ -d /tmp/mydir ] || mkdir /tmp/mydir
```

### Exercise 6
`cd` must be a shell builtin because external commands run in a separate child process. Changing the working directory inside a child process would have no effect on the parent shell once the child exits.

### Exercises 7 & 8
```bash
#!/bin/bash
if [ -f "$1" ]; then
    echo "File '$1' exists."
else
    echo "File '$1' does not exist."
fi
```
Running `./check.sh` initially fails with `Permission denied` because newly created files lack the execute (`x`) bit (`-rw-r--r--`). Running `chmod +x check.sh` updates the permissions to `-rwxr-xr-x`, allowing direct execution.

### Exercise 9
Adding `set -x` enables execution tracing: the shell prints each command prefixed with `+` after variable expansion right before executing it, making it easy to debug scripts.

### Exercise 10
```bash
cp notes.md "notes_$(date +%Y-%m-%d).md"
```

### Exercise 11
```bash
#!/bin/bash
count=0
while "$@"; do
    ((count++))
done
echo "Command failed after $count successful runs."
```

### Exercise 12
```bash
find ~ -type f -name "*.*" | sed -E 's/.*\.([^./]+)$/\1/' | sort | uniq -c | sort -nr | head -n 5
```

### Exercise 13
```bash
find . -type f -name "*.sh" -print0 | xargs -0 wc -l
```

### Exercise 14
```bash
curl -s [https://missing.csail.mit.edu/](https://missing.csail.mit.edu/) | grep -cE "/26"
```

### Exercise 15
```bash
curl -s [https://microsoftedge.github.io/Demos/json-dummy-data/64KB.json](https://microsoftedge.github.io/Demos/json-dummy-data/64KB.json) | jq -r '.[] | select(.version > 6) | .name'
```

### Exercise 16
```bash
awk '$2 > 100 {print $3, $2, $1}' input.txt
```

### Exercise 17
```bash
awk '{print $1}' ~/.bash_history | sort | uniq -c | sort -nr | head -n 10
```
#!/bin/bash
count=0
while "$@"; do
    ((count++))
done
echo "Command failed after $count successful runs."

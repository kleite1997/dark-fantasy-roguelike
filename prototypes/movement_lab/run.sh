#!/bin/sh
# run.sh <game folder> <script> [args]: a lab script against any checkout of the game, without touching it.
game=$1; script=$2; shift 2
exec godot --headless --path "$game" --script "$(cd "$(dirname "$0")" && pwd)/$script" -- "$@"

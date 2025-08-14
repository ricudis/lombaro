#!/usr/bin/env python3
import sys

# Read the commit message from stdin
message = sys.stdin.read()

# Replace CurFlut with Lombaro
new_message = message.replace('CurFlut', 'Lombaro')

# Write the new message to stdout
sys.stdout.write(new_message)

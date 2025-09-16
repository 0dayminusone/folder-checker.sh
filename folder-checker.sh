#!/usr/bin/env bash

# My Vars:
MONITOR_DIR=~/code
KNOWN_FOLDERS_FILE=~/code/scripts/known-folders.txt

touch "$KNOWN_FOLDERS_FILE"

initial_folders=$(/bin/ls -1 "$MONITOR_DIR")

while true; do
  current_folders=$(/bin/ls -1 "$MONITOR_DIR") # Fix hardlinking is bad & doesn't work on nix

  new_folders=$(comm -13 <(echo "$initial_folders") <(echo "$current_folders"))

  mapfile -t known_folders <"$KNOWN_FOLDERS_FILE"

  for folder in $new_folders; do
    if [[ ! " ${known_folders[@]} " =~ " $folder " ]]; then
      # Send notification (desktop unix agnostic)
      notify-send --urgency=critical --app-name=kopia-backup-checker "New folder detected: $folder. Please add this folder's BUILD directory into Kopia."

      # Add the folder to known folders
      echo "$folder" >>"$KNOWN_FOLDERS_FILE"
    fi
  done

  initial_folders="$current_folders"

  sleep 1
done

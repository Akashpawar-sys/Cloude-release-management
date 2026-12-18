#!/usr/bin/env bash
set -Eeuo pipefail
URL="${1:?Usage: bootstrap-ec2.sh <repo-url>}"
DIR=/opt/ecrmp
if [[ ! -d "$DIR/.git" ]]; then git clone "$URL" "$DIR"; else git -C "$DIR" pull --ff-only; fi
chmod 0755 "$DIR"/scripts/*.sh
chown -R ubuntu:ubuntu "$DIR"

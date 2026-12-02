#!/bin/sh
# Start the Publish workflow, as "Run workflow" in the Actions tab does.
# GitHub's own schedule never started it, so a timer on a Linux machine runs
# this script every morning: see "Daily run" in the README.
#
# The token is read from ~/.config/pometki/auth-header, a curl header file
# with the line "Authorization: Bearer <token>", so that it never appears on
# a command line.
reply=$(curl -sS --max-time 60 -X POST -w '\nHTTP %{http_code}' \
  -H 'Accept: application/vnd.github+json' \
  -H @"$HOME/.config/pometki/auth-header" \
  -d '{"ref":"master"}' \
  https://api.github.com/repos/electricant/pometki/actions/workflows/publish.yml/dispatches) || exit
# GitHub's answer: nothing but "HTTP 204" when the run was started
echo "$reply"
case $reply in
  *"HTTP 2"??) exit 0 ;;
  *) exit 1 ;;
esac

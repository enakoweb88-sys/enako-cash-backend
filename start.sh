#!/bin/sh
set -eu
if [ "${FILE_SCANNER_EMBEDDED:-true}" = "true" ]; then
  (until freshclam --config-file=/app/config/freshclam.conf; do
    echo "Cash document scanner signatures unavailable; retrying in 5 minutes." >&2
    sleep 300
  done
  clamd --config-file=/app/config/clamd.conf &
  exec freshclam --config-file=/app/config/freshclam.conf --daemon --foreground=true) &
fi
exec node dist/main.js

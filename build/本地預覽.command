#!/bin/bash
cd "$(dirname "$0")/web" || exit 1
PORT=8788
(sleep 1; open "http://127.0.0.1:$PORT/index.html") &
python3 -m http.server $PORT

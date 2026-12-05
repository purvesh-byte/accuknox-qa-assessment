#!/usr/bin/env bash

# wisecow-handler.sh - Reliable per-connection HTTP handler for Wisecow using socat
# Reads the HTTP request, consumes headers, generates fortune + cowsay, and returns a well-formed HTTP/200 response.

# 1) Read the HTTP request line (e.g. "GET / HTTP/1.1")
read -r request_line

# Handle empty or missing request gracefully
if [ -z "$request_line" ]; then
    printf "HTTP/1.1 400 Bad Request\r\nConnection: close\r\n\r\nBad Request"
    exit 1
fi

# 2) Consume the remaining HTTP request headers until the empty line (\r or blank)
while read -r header; do
    # Remove carriage return if present
    header=$(echo "$header" | tr -d '\r')
    [ -z "$header" ] && break
done

# 3) Generate a fresh fortune and wrap it in cowsay HTML output
fortune_text=$(fortune)
cowsay_html="<pre>$(cowsay "$fortune_text")</pre>"

# 4) Construct the HTTP body with actual newlines using printf -v
printf -v body "<html><head><title>Wisecow</title></head><body>%s</body></html>\n" "$cowsay_html"

# 5) Calculate exact byte length of body using LC_ALL=C and wc -c
body_length=$(printf '%s' "$body" | LC_ALL=C wc -c)

# 6) Output the HTTP/1.1 200 OK response with correct headers and body
printf "HTTP/1.1 200 OK\r\n"
printf "Content-Type: text/html; charset=utf-8\r\n"
printf "Content-Length: %d\r\n" "$body_length"
printf "Connection: close\r\n"
printf "\r\n"
printf '%s' "$body"

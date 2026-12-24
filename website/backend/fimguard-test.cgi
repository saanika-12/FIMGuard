#!/bin/bash

printf 'Content-Type: text/plain\r\n\r\n'

echo "FIMGuard Backend"
echo "=============================="
echo "Backend Status: ONLINE"
echo "Bash CGI: WORKING"
echo "Bash Version: $BASH_VERSION"
echo "Server Time: $(date)"
echo "=============================="
echo "Browser-to-Bash connection successful!"

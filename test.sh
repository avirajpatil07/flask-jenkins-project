#!/bin/bash

set -e

echo "Checking Flask application files..."

test -f app.py
test -f requirements.txt
test -f Dockerfile

echo "All required files are present."

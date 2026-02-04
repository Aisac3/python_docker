#!/bin/bash
set -e

echo "Collecting static files..."
python manage.py collectstatic --no-input --clear 2>/dev/null || true

echo "Running database migrations..."
python manage.py migrate --no-input

echo "Starting application..."
exec "$@"

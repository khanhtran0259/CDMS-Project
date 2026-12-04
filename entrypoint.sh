#!/bin/bash
set -e

SERVICE_TYPE=${SERVICE_TYPE:-$1}

if [ "$SERVICE_TYPE" = "web" ]; then
  cd /cdms-backend
  export DJANGO_SETTINGS_MODULE=cdms.settings

  echo "Applying CDMS database migrations..."
  python manage.py migrate --noinput

  if [ "$ENABLE_VSCODE_DEBUG" = "true" ]; then
    echo "Starting CDMS dev server with debugpy on port 5678..."
    exec python -m debugpy --listen 0.0.0.0:5678 manage.py runserver 0.0.0.0:8000
  else
    echo "Starting CDMS dev server on port 8000..."
    exec python manage.py runserver 0.0.0.0:8000
  fi

elif [ "$SERVICE_TYPE" = "worker" ]; then
  cd /cdms-backend
  export DJANGO_SETTINGS_MODULE=cdms.settings

  echo "Waiting for CDMS database migrations..."
  until python manage.py migrate --check > /dev/null 2>&1; do
    sleep 2
  done

  echo "Starting CDMS background worker..."
  exec python manage.py run_worker

elif [ "$SERVICE_TYPE" = "vietful" ]; then
  cd /vietful-service
  export DJANGO_SETTINGS_MODULE=vietful_config.settings

  echo "Applying VietFul service migrations..."
  python manage.py migrate --noinput

  echo "Starting VietFul emulator server on port 8001..."
  exec python manage.py runserver 0.0.0.0:8001

else
  echo "Executing command: $@"
  exec "$@"
fi
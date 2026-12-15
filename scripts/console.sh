#!/bin/sh
# The Roku's developer console (port 8085): the app's DEBUG prints and crash traces from a sideloaded dev build.
: "${ROKU_HOST:?set ROKU_HOST to the Roku's IP}"
exec nc "$ROKU_HOST" 8085

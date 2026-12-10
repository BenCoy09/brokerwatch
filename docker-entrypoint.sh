#!/bin/bash
set -e

/opt/mosq-2.0.11/src/mosquitto -c /opt/mosq-2.0.11/demo-vuln.conf -d
/opt/mosq-2.0.11/src/mosquitto -c /opt/mosq-2.0.11/demo-weakcreds.conf -d
/opt/mosq-2.0.12/src/mosquitto -c /opt/mosq-2.0.12/demo-patched.conf -d
/opt/mosq-2.0.12/src/mosquitto -c /opt/mosq-2.0.12/demo-strongcreds.conf -d

sleep 2

exec gunicorn --bind 0.0.0.0:${PORT:-10000} app:app

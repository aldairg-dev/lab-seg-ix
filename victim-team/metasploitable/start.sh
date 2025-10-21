#!/bin/bash
set -e

SUPERVISORD=$(which supervisord 2>/dev/null || find /usr -name supervisord 2>/dev/null | head -1)

if [ -z "$SUPERVISORD" ]; then
    echo "supervisord not found, starting services manually..."
    /usr/sbin/sshd -D &
    /usr/sbin/apache2ctl -D FOREGROUND &
    /usr/bin/mysqld_safe &
    tail -f /dev/null
else
    echo "Starting supervisord at: $SUPERVISORD"
    exec $SUPERVISORD -n -c /etc/supervisor/conf.d/supervisord.conf
fi

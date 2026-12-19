#!/usr/bin/env bash
set -u

RIG_HOST="127.0.0.1"
RIG_PORT="4532"
SERIAL_DEV="/dev/ttyUSB0"
BAUD="9600"
RIG_MODEL="3042"

RIG_PID=""

cleanup() {
    if [[ -n "$RIG_PID" ]] && kill -0 "$RIG_PID" 2>/dev/null; then
        echo "Останавливаю rigctld (PID $RIG_PID)..."
        kill "$RIG_PID" 2>/dev/null || true
        wait "$RIG_PID" 2>/dev/null || true
    fi
}
trap cleanup EXIT INT TERM

port_open() {
    (echo >/dev/tcp/"$RIG_HOST"/"$RIG_PORT") >/dev/null 2>&1
}

if port_open; then
    echo "rigctld уже запущен на ${RIG_HOST}:${RIG_PORT}."
else
    if [[ ! -e "$SERIAL_DEV" ]]; then
        echo "Ошибка: устройство $SERIAL_DEV не найдено. Проверьте RS-232C/USB адаптер." >&2
        exit 1
    fi

    echo "Запуск rigctld для IC-R8500 (модель $RIG_MODEL)..."
    rigctld -m "$RIG_MODEL" -r "$SERIAL_DEV" -s "$BAUD" -T "$RIG_HOST" -t "$RIG_PORT" &
    RIG_PID=$!

    for _ in {1..25}; do
        if ! kill -0 "$RIG_PID" 2>/dev/null; then
            echo "Ошибка: rigctld завершился сразу после запуска." >&2
            exit 1
        fi
        if port_open; then
            break
        fi
        sleep 0.2
    done

    if ! port_open; then
        echo "Ошибка: порт ${RIG_HOST}:${RIG_PORT} не открылся вовремя." >&2
        exit 1
    fi
fi

echo "Запуск SDR++..."
sdrpp --autostart

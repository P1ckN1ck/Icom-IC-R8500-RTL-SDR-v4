#!/usr/bin/env bash
# Скрипт синхронизации частоты Icom IC-R8500 <-> SDR++ через Hamlib (rigctld)
# В SDR++ необходимо включить модуль "Rigctl Client" (127.0.0.1:4532)
# и указать смещение ПЧ (IF Offset) 10.7 МГц (10700000 Гц).

# Параметры подключения Icom IC-R8500 (CI-V)
# Модель в Hamlib 4.x: 3009 (для старых версий Hamlib 3.x используйте 309)
RIG_MODEL="3009"
SERIAL_PORT="/dev/ttyUSB0"
BAUD_RATE="9600"
CIV_ADDR="0x4A"
RIGCTL_HOST="127.0.0.1"
RIGCTL_PORT="4532"
LOG_FILE="$HOME/.config/sdrpp/icom_sync.log"

mkdir -p "$(dirname "$LOG_FILE")"

# Проверка наличия rigctld (пакет libhamlib-utils в Debian)
if ! command -v rigctld &> /dev/null; then
    echo "$(date '+%Y-%m-%d %H:%M:%S') - Ошибка: 'rigctld' не установлен. Выполните: sudo apt install libhamlib-utils" >> "$LOG_FILE"
    exit 1
fi

# Проверка, не запущен ли rigctld уже
if pgrep -x "rigctld" > /dev/null; then
    echo "$(date '+%Y-%m-%d %H:%M:%S') - rigctld уже запущен." >> "$LOG_FILE"
    exit 0
fi

# Ожидание появления USB-адаптера CI-V (до 10 секунд)
for i in {1..10}; do
    if [ -e "$SERIAL_PORT" ]; then
        break
    fi
    sleep 1
done

if [ ! -e "$SERIAL_PORT" ]; then
    echo "$(date '+%Y-%m-%d %H:%M:%S') - Ошибка: порт $SERIAL_PORT не найден. Проверьте подключение кабеля CI-V." >> "$LOG_FILE"
    exit 1
fi

echo "$(date '+%Y-%m-%d %H:%M:%S') - Запуск rigctld для Icom IC-R8500 на $SERIAL_PORT ($BAUD_RATE бод)..." >> "$LOG_FILE"

# Запуск сервера rigctld в фоновом режиме
nohup rigctld \
    -m "$RIG_MODEL" \
    -r "$SERIAL_PORT" \
    -s "$BAUD_RATE" \
    -c "$CIV_ADDR" \
    -T "$RIGCTL_HOST" \
    -t "$RIGCTL_PORT" \
    >> "$LOG_FILE" 2>&1 &
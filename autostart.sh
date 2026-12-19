#!/usr/bin/env bash
# Скрипт автозапуска станции мониторинга для Debian Linux
# 1. Выдерживает паузу для инициализации USB (RTL-SDR V4 и CI-V адаптер) и аудиосервера
# 2. Запускает синхронизацию Icom IC-R8500 (rigctld)
# 3. Запускает SDR++

DELAY=3
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
LOG_FILE="$HOME/.config/sdrpp/autostart.log"

# Ждём инициализации оборудования и графической сессии
sleep "$DELAY"

# Создаём директорию для логов, если её нет
mkdir -p "$(dirname "$LOG_FILE")"

# 1. Запуск скрипта синхронизации Icom IC-R8500 (rigctld)
if [ -x "$SCRIPT_DIR/icom_sync.sh" ]; then
    echo "$(date '+%Y-%m-%d %H:%M:%S') - Запуск синхронизации Icom IC-R8500..." >> "$LOG_FILE"
    "$SCRIPT_DIR/icom_sync.sh"
    sleep 1
else
    echo "$(date '+%Y-%m-%d %H:%M:%S') - Предупреждение: icom_sync.sh не найден или не исполняемый." >> "$LOG_FILE"
fi

# 2. Проверка и запуск SDR++
if pgrep -x "sdrpp" > /dev/null; then
    echo "$(date '+%Y-%m-%d %H:%M:%S') - SDR++ уже запущен." >> "$LOG_FILE"
    exit 0
fi

echo "$(date '+%Y-%m-%d %H:%M:%S') - Запуск SDR++..." >> "$LOG_FILE"
nohup sdrpp >> "$LOG_FILE" 2>&1 &
#!/usr/bin/env bash
# Интерактивный скрипт декодирования цифровых радиостанций через DSD-FME
# Работает в связке с SDR++ (Network Sink: TCP 127.0.0.1:7355)

TCP_HOST="127.0.0.1"
TCP_PORT="7355"
RECORD_DIR="$HOME/radio_records"

# Проверка наличия dsd-fme
if ! command -v dsd-fme &> /dev/null; then
    echo "Ошибка: программа 'dsd-fme' не найдена в системе."
    echo "Установите DSD-FME и убедитесь, что бинарный файл доступен в PATH."
    exit 1
fi

clear
echo "=================================================="
echo "     DSD-FME Декодер цифровых радиостанций        "
echo "     Источник: SDR++ (TCP ${TCP_HOST}:${TCP_PORT}) "
echo "=================================================="
echo "1) AUTO   - Автоопределение протокола (DMR, P25, YSF и др.)"
echo "2) DMR    - Принудительный DMR (MS / BS, симплекс и ретрансляторы)"
echo "3) NXDN48 - Узкополосный NXDN 4800 (6.25 кГц, телеметрия/голос)"
echo "4) NXDN96 - Широкополосный NXDN 9600 (12.5 кГц)"
echo "5) P25    - APCO P25 (Phase 1 / Phase 2)"
echo "0) Выход"
echo "--------------------------------------------------"
read -rp "Выберите режим [1-5]: " MODE_CHOICE

case "$MODE_CHOICE" in
    1) MODE_FLAG="-fa" ; MODE_NAME="AUTO" ;;
    2) MODE_FLAG="-fs" ; MODE_NAME="DMR" ;;
    3) MODE_FLAG="-fn" ; MODE_NAME="NXDN48" ;;
    4) MODE_FLAG="-fN" ; MODE_NAME="NXDN96" ;;
    5) MODE_FLAG="-f1" ; MODE_NAME="P25" ;;
    0) exit 0 ;;
    *) echo "Неверный выбор."; exit 1 ;;
esac

read -rp "Включить запись декодированного голоса в WAV? [y/N]: " REC_CHOICE

REC_FLAG=""
if [[ "$REC_CHOICE" =~ ^[YyДд]$ ]]; then
    mkdir -p "$RECORD_DIR"
    TIMESTAMP=$(date '+%Y%m%d_%H%M%S')
    WAV_FILE="${RECORD_DIR}/${MODE_NAME}_${TIMESTAMP}.wav"
    REC_FLAG="-w ${WAV_FILE}"
    echo "Запись будет сохранена в: ${WAV_FILE}"
fi

echo ""
echo "Запуск DSD-FME в режиме [${MODE_NAME}]..."
echo "Для выхода нажмите 'q' в окне DSD-FME или Ctrl+C."
sleep 1

# Запуск декодера с выводом звука в PulseAudio и интерфейсом ncurses (-N)
# shellcheck disable=SC2086
dsd-fme ${MODE_FLAG} -i "tcp:${TCP_HOST}:${TCP_PORT}" -o pulse -N ${REC_FLAG} 2> /dev/null
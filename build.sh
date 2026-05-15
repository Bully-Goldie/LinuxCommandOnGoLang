#!/bin/bash

# Создаем папку для сборки, если её нет
BUILD_DIR="./build"
mkdir -p "$BUILD_DIR"
chmod 777 ./build

success=0
failed=0

# Автоматически добавляем PROMPT_COMMAND в ~/.bashrc
BASHRC="$HOME/.bashrc"
PROMPT_LINE='export PROMPT_COMMAND="history -a"'

if ! grep -qF "$PROMPT_LINE" "$BASHRC" 2>/dev/null; then
    echo "$PROMPT_LINE" >> "$BASHRC"
    NEED_SOURCE=1
else
    NEED_SOURCE=0
fi

# Используем find для поиска всех .go файлов во всех подпапках
# Исключаем саму папку build, чтобы не пытаться собирать бинарники из неё
find . -type f -name "*.go" -not -path "./$BUILD_DIR/*" | while read -r go_file; do
    # Получаем только имя файла без пути и расширения
    filename=$(basename "$go_file")
    bin_name="${filename%.go}"
    
    echo "Сборка $go_file → $BUILD_DIR/$bin_name"
    
    # Собираем и кладем результат в папку build
    go build -o "$BUILD_DIR/$bin_name" "$go_file"
    
    if [ $? -eq 0 ]; then
        echo "Сборка успешна"
        ((success++))
    else
        echo "Ошибка сборки: $go_file"
        ((failed++))
    fi
done

echo -e "\nГотово! Все исполняемые файлы находятся в папке: $BUILD_DIR\n"

if [ "$NEED_SOURCE" -eq 1 ]; then
    echo ""
    echo "Выполните: source ~/.bashrc"
fi

[ $failed -eq 0 ] || exit 1
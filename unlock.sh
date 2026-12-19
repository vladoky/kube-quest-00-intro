#!/usr/bin/env bash
# Отмычка КУБ-КВЕСТА: расшифровывает seal-0N.tar.enc или final.zip.enc.
# Использование: ./unlock.sh seal-02.tar.enc
# Пароль спросит интерактивно (или: PASS=слово ./unlock.sh ...)
set -euo pipefail

f="${1:?укажи файл .enc}"
[ -f "$f" ] || { echo "нет такого файла: $f"; exit 1; }

if [ -z "${PASS:-}" ]; then
  read -rsp "ключ: " PASS; echo
fi

dec() { # пробуем современный pbkdf2, иначе — старый режим
  openssl enc -d -aes-256-cbc -pbkdf2 -iter 100000 -pass "pass:$PASS" -in "$f" 2>/dev/null \
    || openssl enc -d -aes-256-cbc -pass "pass:$PASS" -in "$f"
}

tmp="$(mktemp)"
if ! dec > "$tmp"; then
  rm -f "$tmp"
  echo "не подошло. либо ключ неверен, либо это не тот файл."
  exit 1
fi

case "$f" in
  *.tar.enc)
    dir="${f%.tar.enc}"
    mkdir -p "$dir"
    tar -xf "$tmp" -C .
    echo ">> печать снята: смотри каталог ${dir}/"
    ;;
  *.zip.enc)
    out="grail-out"
    mkdir -p "$out"
    unzip -o -q "$tmp" -d "$out"
    echo ">> Грааль открыт: смотри каталог ${out}/"
    ;;
  *)
    echo ">> расшифровано в stdout:"
    cat "$tmp"
    ;;
esac
rm -f "$tmp"

#!/bin/bash

# ==============================================
# 3X-UI + VLESS в Docker — скрипт установки
# ==============================================

set -e  # остановить скрипт при любой ошибке

echo ">>> Шаг 1: Обновляем систему"
apt update && apt upgrade -y

echo ">>> Шаг 2: Устанавливаем Docker"
curl -fsSL https://get.docker.com | sh

# Добавляем текущего пользователя в группу docker (если не root)
if [ "$USER" != "root" ]; then
  usermod -aG docker "$USER"
  echo ">>> Пользователь $USER добавлен в группу docker."
  echo ">>> После завершения скрипта выполни: newgrp docker"
fi

echo ">>> Шаг 3: Открываем порты в UFW"
ufw allow 22/tcp     # SSH — обязательно, иначе потеряешь доступ
ufw allow 2053/tcp   # Панель 3X-UI
ufw allow 443/tcp    # VLESS
ufw allow 443/udp    # VLESS UDP
ufw --force enable

echo ">>> Шаг 4: Запускаем контейнеры"
cp env.example .env
docker compose up -d

echo ""
echo ">>> Готово! Все три контейнера запущены: 3x-ui, watchtower, fail2ban"
echo ""
echo ">>> Проверь статус контейнеров:"
echo "    docker compose ps"
echo ""
echo ">>> Открой панель в браузере:"
echo "    http://$(curl -s ifconfig.me):2053"
echo ""
echo ">>> Статус fail2ban:"
echo "    docker compose logs fail2ban"

#!/bin/bash
# Готує сервер: пакети і користувач deploy, під яким працює Capistrano
set -e

public_key="$1"

echo "1. Встановлюю пакети"
export DEBIAN_FRONTEND=noninteractive
apt-get update -qq
apt-get install -y -qq nginx git python3-venv sqlite3 curl > /dev/null
rm -f /etc/nginx/sites-enabled/default

echo "2. Створюю користувача deploy"
id deploy > /dev/null 2>&1 || useradd --create-home --shell /bin/bash deploy
install -d -m 700 -o deploy -g deploy /home/deploy/.ssh
echo "$public_key" > /home/deploy/.ssh/authorized_keys
chown deploy:deploy /home/deploy/.ssh/authorized_keys
chmod 600 /home/deploy/.ssh/authorized_keys

# Навчальний сервер: дозволяю deploy виконувати sudo без пароля
echo "deploy ALL=(ALL) NOPASSWD:ALL" > /etc/sudoers.d/deploy
chmod 440 /etc/sudoers.d/deploy

echo "3. Сервер готовий"

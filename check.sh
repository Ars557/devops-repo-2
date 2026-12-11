#!/usr/bin/env bash
# Сценарий демонстрации для отчёта: выполняет все проверки по порядку.
set -u
step() { echo; echo "===== $* ====="; }

[ -f .env ] || cp .env.example .env

step "docker compose config -q";        docker compose config -q && echo "config OK"
step "docker compose up -d --build";    docker compose up -d --build
step "ожидание готовности";             sleep 8
step "docker compose ps";               docker compose ps
step "docker images app-backend";       docker images app-backend
step "пользователь в образе";           docker inspect -f '{{.Config.User}}' app-backend:1.0.0
step "история слоёв образа";            docker history app-backend:1.0.0
step "shell в образе отсутствует";      docker compose exec app sh -c 'echo hi' || echo "-> shell нет, как и задумано"
step "у БД нет внешних портов";         echo "ports: [$(docker port app-db)]"
step "curl /";                          curl -s -o /dev/null -w "HTTP %{http_code}\n" http://localhost:${APP_PORT:-8080}/
step "curl /api/items";                 curl -s http://localhost:${APP_PORT:-8080}/api/items; echo
step "данные в БД";                     docker compose exec -T db sh -c 'psql -U "$POSTGRES_USER" -d "$POSTGRES_DB" -c "SELECT * FROM items;"'
step "docker compose logs";             docker compose logs --no-color

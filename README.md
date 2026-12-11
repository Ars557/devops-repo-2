# Практическое занятие 2. Docker и Docker Compose

Fullstack-приложение: Go backend (раздаёт frontend и JSON API `/api/items`) + PostgreSQL.

## Структура

```
devops-repo-2/
├── backend/
│   ├── Dockerfile      # multi-stage: golang:1.22-alpine -> distroless/static:nonroot
│   ├── go.mod
│   ├── go.sum
│   └── main.go
├── frontend/
│   ├── index.html
│   ├── app.js
│   └── style.css
├── init/
│   └── 01_seed.sql     # создание таблицы items и тестовые данные
├── docker-compose.yml
├── .env.example        # шаблон .env (сам .env в .gitignore)
├── .dockerignore
├── .gitignore
└── check.sh          # сценарий демонстрации для отчёта
```

## Запуск

```bash
cp .env.example .env          # Windows: copy .env.example .env
docker compose config -q      # проверка файла
docker compose up -d --build
docker compose ps
curl -s http://localhost:8080/api/items     # Windows PowerShell: curl.exe -s ...
docker compose logs app
```

Открыть в браузере: http://localhost:8080

## Проверки

```bash
docker images app-backend                       # размер образа (~10 МБ)
docker inspect -f '{{.Config.User}}' app-backend:1.0.0   # nonroot:nonroot
docker compose exec app sh                      # ошибка: в образе нет shell
docker port app-db                              # пусто: у БД нет внешних портов
```

Остановка: `docker compose down` (с удалением тома: `docker compose down -v`).

Если `go mod download` сообщит о несовпадении контрольной суммы, выполните в
каталоге `backend` команду `go mod tidy` и пересоберите образ.

-- init/01_seed.sql — выполняется автоматически при первом старте postgres
-- (только если том db_data пуст)
CREATE TABLE IF NOT EXISTS items (
    id   SERIAL PRIMARY KEY,
    name TEXT NOT NULL
);
INSERT INTO items (name) VALUES ('first item'), ('second item'), ('third item');

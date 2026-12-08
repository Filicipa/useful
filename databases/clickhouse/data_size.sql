-- 1. Использование дискового пространства.
-- Показывает общий объём, свободное и занятое место на дисках ClickHouse.

SELECT
    name,
    path,
    formatReadableSize(total_space) AS total,
    formatReadableSize(free_space) AS free,
    formatReadableSize(total_space - free_space) AS used,
    round(
        100.0 * (total_space - free_space) /
        nullIf(total_space, 0), 2
    ) AS used_percent
FROM system.disks;


-- 2. Размер и компрессия данных по базам данных.
-- Позволяет сравнить объём прикладных и системных данных,
-- эффективность сжатия и количество активных частей.

SELECT
    database,
    formatReadableSize(sum(bytes_on_disk)) AS size,
    formatReadableSize(sum(data_compressed_bytes)) AS compressed,
    formatReadableSize(sum(data_uncompressed_bytes)) AS uncompressed,
    round(
        sum(data_uncompressed_bytes) /
        nullIf(sum(data_compressed_bytes), 0), 2
    ) AS compression_ratio,
    sum(rows) AS rows,
    count() AS parts
FROM system.parts
WHERE active
GROUP BY database
ORDER BY sum(bytes_on_disk) DESC;


-- 3. Топ-30 таблиц по занимаемому дисковому пространству.
-- Позволяет определить наиболее объёмные таблицы,
-- включая прикладные данные, резервные таблицы и системные логи.

SELECT
    database,
    `table`,
    formatReadableSize(sum(bytes_on_disk)) AS size,
    sum(rows) AS rows,
    count() AS parts
FROM system.parts
WHERE active
GROUP BY database, `table`
ORDER BY sum(bytes_on_disk) DESC
LIMIT 30;


-- 4. Размер всех системных таблиц на диске.
-- Позволяет выявить разрастание системных логов,
-- включая старые таблицы с суффиксами _0, _1 и т.д.

SELECT
    `table`,
    formatReadableSize(sum(bytes_on_disk)) AS size,
    sum(rows) AS rows
FROM system.parts
WHERE database = 'system' AND active
GROUP BY `table`
ORDER BY sum(bytes_on_disk) DESC;


-- 5. Проверка конфигурации системных таблиц и TTL.
-- Показывает фактические параметры движка, партиционирование
-- и настроенные правила хранения данных (retention).

SELECT
    name,
    formatReadableSize(total_bytes) AS size,
    total_rows AS rows,
    engine_full
FROM system.tables
WHERE database = 'system'
    AND engine LIKE '%MergeTree'
ORDER BY total_bytes DESC
FORMAT Vertical;


-- 6. Размер неактивных частей таблиц.
-- Позволяет выявить данные, оставшиеся после merge-операций
-- и мутаций, которые ещё не были физически удалены.

SELECT
    database,
    `table`,
    formatReadableSize(sum(bytes_on_disk)) AS size,
    count() AS parts
FROM system.parts
WHERE NOT active
GROUP BY database, `table`
ORDER BY sum(bytes_on_disk) DESC
LIMIT 20;


-- 7. Текущие фоновые операции MergeTree.
-- Показывает активные merge-операции и мутации,
-- их продолжительность, прогресс, объём данных и потребление RAM.

SELECT
    database,
    `table`,
    round(elapsed, 2) AS elapsed_sec,
    round(progress * 100, 2) AS progress_percent,
    num_parts,
    formatReadableSize(total_size_bytes_compressed) AS size,
    formatReadableSize(memory_usage) AS memory,
    is_mutation
FROM system.merges
ORDER BY elapsed DESC;
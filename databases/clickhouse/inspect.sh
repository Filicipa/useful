# Общее использование дискового пространства
df -h /

# Размер директорий ClickHouse
sudo du -h --max-depth=1 ~/clickhouse | sort -hr

# Детализация директории с данными ClickHouse
sudo du -h --max-depth=1 ~/clickhouse/data_clickhouse | sort -hr

# Фактическая объединённая конфигурация ClickHouse
docker exec clickhouse cat \
  /var/lib/clickhouse/preprocessed_configs/config.xml
-- COD MOD by EnCiK
-- Migracja 001: trwałe dane profilu, portfela i statystyk.
-- Zalecany silnik: MariaDB 10.11 LTS lub nowsza, InnoDB.
-- MySQL 8 wymaga osobnego testu zgodnosci sterownika SQLx i pluginu uwierzytelniania konta.
-- Znaczniki czasu zakladaja strefe serwera bazy ustawiona na UTC (+00:00).
-- Model EXP i przydział statystyk celowo nie są tu definiowane.

CREATE TABLE IF NOT EXISTS cod_schema_migrations (
    migration_id VARCHAR(64) NOT NULL,
    applied_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (migration_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS cod_players (
    player_id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
    steamid VARCHAR(35) NOT NULL,
    nickname VARCHAR(32) NOT NULL DEFAULT '',
    first_seen DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    last_seen DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    playtime_seconds BIGINT UNSIGNED NOT NULL DEFAULT 0,
    PRIMARY KEY (player_id),
    UNIQUE KEY uq_cod_players_steamid (steamid),
    KEY idx_cod_players_last_seen (last_seen)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS cod_player_wallets (
    player_id BIGINT UNSIGNED NOT NULL,
    aura BIGINT UNSIGNED NOT NULL DEFAULT 0,
    premium_currency BIGINT UNSIGNED NOT NULL DEFAULT 0,
    updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    PRIMARY KEY (player_id),
    CONSTRAINT fk_cod_wallet_player
        FOREIGN KEY (player_id) REFERENCES cod_players(player_id)
        ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS cod_player_stats (
    player_id BIGINT UNSIGNED NOT NULL,
    kills BIGINT UNSIGNED NOT NULL DEFAULT 0,
    deaths BIGINT UNSIGNED NOT NULL DEFAULT 0,
    headshots BIGINT UNSIGNED NOT NULL DEFAULT 0,
    boss_kills BIGINT UNSIGNED NOT NULL DEFAULT 0,
    updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    PRIMARY KEY (player_id),
    CONSTRAINT fk_cod_stats_player
        FOREIGN KEY (player_id) REFERENCES cod_players(player_id)
        ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Ujednolicenie identyfikatora, gdy wczesna wersja migracji byla juz testowo zastosowana.
UPDATE cod_schema_migrations
SET migration_id = '001_initial_schema'
WHERE migration_id = '001_initial_player_data';

INSERT IGNORE INTO cod_schema_migrations (migration_id)
VALUES ('001_initial_schema');

-- ============================================================
--  Downtown Cab Co. - Schema SQL
--  À importer dans votre base de données FiveM
-- ============================================================

CREATE TABLE IF NOT EXISTS `taxi_billing` (
    `id`               INT          NOT NULL AUTO_INCREMENT,
    `driver_identifier`VARCHAR(60)  NOT NULL,
    `driver_name`      VARCHAR(60)  NOT NULL DEFAULT 'Inconnu',
    `client_name`      VARCHAR(60)  NOT NULL,
    `destination`      VARCHAR(100) NOT NULL,
    `km`               FLOAT        NOT NULL DEFAULT 0,
    `fare`             FLOAT        NOT NULL DEFAULT 0,
    `tip`              FLOAT        NOT NULL DEFAULT 0,
    `total`            FLOAT        NOT NULL DEFAULT 0,
    `driver_share`     FLOAT        NOT NULL DEFAULT 0,
    `company_share`    FLOAT        NOT NULL DEFAULT 0,
    `date`             VARCHAR(20)  NOT NULL,
    `payment_method`   VARCHAR(20)  NOT NULL DEFAULT 'cash',
    PRIMARY KEY (`id`),
    INDEX `idx_driver` (`driver_identifier`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- Compte société (si pas déjà existant)
INSERT IGNORE INTO `society_accounts` (`name`, `money`, `label`)
VALUES ('society_downtowncab', 0, 'Downtown Cab Co.');

-- @(#)spi.sql	1.1 94/04/24
-- @(#)Table used for demonstrating multi-screen input

CREATE DATABASE fglbld;

CREATE TABLE spi
(
    tabname         CHAR(18) NOT NULL,
    pkcol           CHAR(18) NOT NULL,
    menuname        CHAR(18) NOT NULL,
    basename        CHAR(7) NOT NULL,
    opt_ins         CHAR(1) DEFAULT 'Y' NOT NULL
                    CHECK (opt_ins IN ('Y', 'N'))     CONSTRAINT c1_spi,
    afterfield      CHAR(1) DEFAULT 'Y' NOT NULL
                    CHECK (afterfield IN ('Y', 'N'))  CONSTRAINT c2_spi,
    beforefield     CHAR(1) DEFAULT 'Y' NOT NULL
                    CHECK (beforefield IN ('Y', 'N')) CONSTRAINT c3_spi,
    controlb        CHAR(1) DEFAULT 'Y' NOT NULL
                    CHECK (controlb IN ('Y', 'N'))    CONSTRAINT c4_spi,
    controlp        CHAR(1) DEFAULT 'Y' NOT NULL
                    CHECK (controlp IN ('Y', 'N'))    CONSTRAINT c5_spi,
    opt_del         CHAR(1) DEFAULT 'Y' NOT NULL
                    CHECK (opt_del IN ('Y', 'N'))     CONSTRAINT c6_spi,
    opt_upd         CHAR(1) DEFAULT 'Y' NOT NULL
                    CHECK (opt_upd IN ('Y', 'N'))     CONSTRAINT c7_spi,
    opt_rep         CHAR(1) DEFAULT 'Y' NOT NULL
                    CHECK (opt_rep IN ('Y', 'N'))     CONSTRAINT c8_spi,
    opt_sh          CHAR(1) DEFAULT 'Y' NOT NULL
                    CHECK (opt_sh IN ('Y', 'N'))      CONSTRAINT c9_spi
);

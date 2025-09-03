-- SELEZIONARE IL NUOVO DATABASE

CREATE USER 'operatore'@'localhost' IDENTIFIED BY '1234';

GRANT SELECT ON * TO 'operatore'@'localhost';
GRANT INSERT ON `persone` TO 'operatore'@'localhost';
GRANT UPDATE ON `persone` TO 'operatore'@'localhost';
GRANT INSERT ON `viaggi` TO 'operatore'@'localhost';
-- Consento i seguenti due privilegi solo perché nella chiave esterna di "biglietti" 
-- che si riferisce a istanze di "viaggi", "ON UPDATE" e "ON DELETE" sono impostate su
-- "RESTRICT"
GRANT UPDATE ON `viaggi` TO 'operatore'@'localhost';
GRANT DELETE ON `viaggi` TO 'operatore'@'localhost';

GRANT EXECUTE ON PROCEDURE `reserve_add` TO 'operatore'@'localhost';
GRANT EXECUTE ON PROCEDURE `initialize_travel` TO 'operatore'@'localhost';
GRANT EXECUTE ON PROCEDURE `cambio_pass` TO 'operatore'@'localhost';
GRANT EXECUTE ON PROCEDURE `cambio_volo` TO 'operatore'@'localhost';
GRANT EXECUTE ON PROCEDURE `commissionicompagnia` TO 'operatore'@'localhost';

FLUSH PRIVILEGES;
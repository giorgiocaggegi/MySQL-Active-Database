CREATE DEFINER=`root`@`localhost` PROCEDURE `commissionicompagnia`(comp CHAR(3), datainizio DATE, datafine DATE)
BEGIN
	DECLARE perc TINYINT;
    DECLARE somma DECIMAL(10,2);
    DECLARE nomecomp VARCHAR(45);
	
	IF datafine < datainizio THEN
		SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'date non valide';
	END IF;
    
    IF NOT EXISTS(SELECT * FROM `compagnie` WHERE `iata_v`=comp)
    THEN
		SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'compagnia non valida';
	END IF;
    
    
    
    SELECT SUM(c.`importo`) INTO somma
    FROM `voli` v JOIN `biglietti` b ON b.`volo` = v.`flight_id` 
		JOIN conferme c ON c.`biglietto` = b.`etcode`
    WHERE v.`comp` = comp AND
		  c.`dataemis` < datafine AND
          c.`dataemis` > datainizio
    GROUP BY v.`comp`;
    
    SELECT `nomecom`, `commis` INTO nomecomp, perc FROM `compagnie` WHERE `iata_v`=comp;
    SET somma = (somma * perc) / 100;
    
    SELECT nomecomp AS 'compagnia', somma AS 'commissioni';
    
END
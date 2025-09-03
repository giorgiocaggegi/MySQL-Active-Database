CREATE DEFINER=`root`@`localhost` PROCEDURE `cambio_pass`(etcode_old CHAR(16), pers_new INT, pos BOOLEAN)
BEGIN
	-- etcode_old indica il biglietto per il quale effettuare il cambio
    -- del passeggero
    -- pers_new indica il nuovo passeggero
    
    DECLARE flight_par INT; -- Ospiterà il codice del volo
    DECLARE pers_old INT; -- Ospiterà il codice del vecchio passeggero
    DECLARE trav_par INT; -- Ospiterà il codice del viaggio
    DECLARE datanas_par DATE; -- Ospiterà la data di nascita del nuovo passeggero
	DECLARE eta INT; -- Ospiterà l'età del nuovo passeggero
	DECLARE nmagg INT; -- Indicherà il num. di maggiorenni membri del viaggio nel volo indicato
	DECLARE nbamb INT; -- Indicherà il num. di bambini membri del viaggio nel volo indicato
	DECLARE etcode_new CHAR(16); -- Ospiterà il nuovo etcode
	DECLARE flag BOOLEAN DEFAULT false; -- Serve per gestire un ciclo
    DECLARE importo_par DECIMAL(10, 2) DEFAULT 60; -- Il cambio di passeggero ha tariffa fissa
	DECLARE rif_pag_par VARCHAR(10) DEFAULT NULL; -- Ospiterà l'eventuale riferimento di pagamento elettronico
    
    DECLARE errormsg VARCHAR(128) DEFAULT 'generico'; 
	DECLARE EXIT HANDLER FOR SQLEXCEPTION 
	BEGIN
		ROLLBACK;
        SET errormsg = CONCAT('Errore nella trans.: ', errormsg);
		SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = errormsg;
	END;
    
    START TRANSACTION;
    
    -- Acquisisco il codice del vecchio volo
    SELECT `volo` INTO flight_par
    FROM `biglietti`
    WHERE `etcode`=etcode_old;
    
    -- Controlli di validità
    IF (
		NOT EXISTS(SELECT * FROM `biglietti` WHERE `etcode` = etcode_old) OR
        NOT EXISTS(SELECT * FROM `persone` WHERE `pers_id` = pers_new)
    ) THEN 
		SET errormsg = 'indicare parametri validi';
		SIGNAL SQLSTATE '45000';
	END IF;
    
    -- Controllo che il nuovo passeggero sia diverso dall'intestatario 
    -- dell'attuale biglietto
    SELECT `pass` INTO pers_old FROM `biglietti` WHERE `etcode`=etcode_old;
    IF pers_old = pers_new THEN 
		SET errormsg = 'indicare diverso passeggero dall\'intestatario del biglietto';
		SIGNAL SQLSTATE '45000';
	END IF;
    
    -- Bisogna controllare che il vecchio biglietto
    -- sia valido
    IF NOT EXISTS(
		SELECT * 
		FROM `biglietti`
        WHERE `etcode`=etcode_old AND
			  `valid`=true
	) THEN 
		SET errormsg = 'biglietto indicato non valido';
		SIGNAL SQLSTATE '45000';
	END IF;
    
    -- Bisogna controllare
    -- che il volo al quale si riferisce il biglietto
    -- non abbia data di partenza inferiore a 3 giorni
    -- dalla data odierna e che non sia stato cancellato
    IF NOT EXISTS(
		SELECT * 
		FROM `voli`
        WHERE `flight_id`=flight_par AND
			  DATE(`sched`) >= CURDATE() AND
			  DATEDIFF(DATE(`sched`), CURDATE()) > 3 AND
              (`status` = 'in orario' OR `status` = 'ritardo')
	) THEN 
		SET errormsg = 'cambio volo non possibile';
		SIGNAL SQLSTATE '45000';
	END IF;
    
    -- Acquisisco il codice del viaggio 
    SELECT `viaggio` INTO trav_par FROM `biglietti` WHERE `etcode`=etcode_old;
    
    -- Acquisisco la data di nascita e l'età del nuovo passeggero
	SELECT `datanas` INTO datanas_par FROM `persone` WHERE `pers_id` = pers_new;
	SELECT TIMESTAMPDIFF(YEAR, datanas_par, CURDATE()) INTO eta;
    
	-- Se il nuovo passeggero è un bambino, devo verificare che
	-- i passeggeri maggiorenni membri del viaggio siano strettamente maggiori
	-- dei bambini, nel volo del quale si sta cercando di cambiare il biglietto
    -- (non considerando il passeggero da sostituire)
	IF eta < 3 THEN
		SELECT COUNT(DISTINCT p.`pers_id`) INTO nmagg
		FROM `biglietti` b JOIN `persone` p ON b.`pass` = p.`pers_id`
		WHERE b.`viaggio` = trav_par AND b.`volo` = flight_par
			AND b.`valid` = true AND b.`pass` <> pers_old
			AND TIMESTAMPDIFF(YEAR, p.`datanas`, CURDATE()) > 17
		GROUP BY p.`pers_id`;
        
		SELECT COUNT(DISTINCT p.`pers_id`) INTO nbamb
		FROM `biglietti` b JOIN `persone` p ON b.`pass` = p.`pers_id`
		WHERE b.`viaggio` = trav_par AND b.`volo` = flight_par
			AND b.`valid` = true AND b.`pass` <> pers_old
			AND TIMESTAMPDIFF(YEAR, p.`datanas`, CURDATE()) < 3
		GROUP BY p.`pers_id`;
			
		IF (nmagg <= nbamb) THEN 
			SET errormsg = 'è accompagnabile al più un bambino per passeggero maggiorenne';
			SIGNAL SQLSTATE '45000';
		END IF;
	END IF;

	-- Qui si assume che i parametri nome, cognome e datanas del nuovo passeggero
	-- vengano passati all'API
	-- della compagnia aerea, che il posto venga prenotato e che essa ritorni l'etcode.
	-- Per simulare ciò, uso un valore casuale.
	WHILE NOT flag DO
		SET etcode_new = HEX(RANDOM_BYTES(8));
		IF NOT EXISTS(SELECT * FROM `biglietti` WHERE `etcode` = etcode_new) THEN
		  SET flag = true;
		END IF;
	END WHILE;
	SET flag = false;
  
	-- Marcatura 'non-valid' del vecchio biglietto
	UPDATE `biglietti`
	SET `valid`=false
	WHERE `etcode`=etcode_old;
    
	-- Aggiunta del nuovo biglietto al database
	INSERT INTO `GestioneVoli`.`biglietti` (`etcode`,`valid`,`viaggio`,`volo`,`pass`)
	VALUES (etcode_new,true,trav_par,flight_par,pers_new);

	-- Aggiunta della fattura di conferma se il passeggero è pagante
	IF eta >= 3 THEN
		INSERT INTO `GestioneVoli`.`conferme` (`dataemis`,`importo`,`biglietto`)
		VALUES (CURDATE(),0,etcode_new);
	END IF;
  
	-- Aggiunta della fattura di modifica. Il costo per il cambio del passeggero
	-- ha una tariffa fissa di 60 euro, anche nel caso in cui il nuovo passeggero sia
	-- un bambino: anche i neonati devono possedere la carta d'identità per poter
	-- procedere all'imbarco, che deve avere dati che coincidono con quelli indicati
	-- per la generazione del biglietto.
	-- Simulo un nuovo eventuale rif_pag per il pagamento della tariffa.
	IF pos THEN
		WHILE NOT flag DO
			SELECT LEFT(HEX(RANDOM_BYTES(8)), 10) INTO rif_pag_par;
			IF NOT EXISTS(SELECT * FROM `conferme` WHERE `rif_pag` = rif_pag_par) AND
			   NOT EXISTS(SELECT * FROM `modifiche` WHERE `rif_pag` = rif_pag_par)
			THEN
				SET flag = true;
			END IF;
		END WHILE;
	END IF;
  
	INSERT INTO `GestioneVoli`.`modifiche` (`dataemis`,`importo`,`rif_pag`,`new_bigl`,`old_bigl`,`tipo`)
	VALUES (CURDATE(),importo_par,rif_pag_par,etcode_new,etcode_old,false);
    
	COMMIT;
    
END
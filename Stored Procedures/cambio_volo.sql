CREATE DEFINER=`root`@`localhost` PROCEDURE `cambio_volo`(etcode_old CHAR(16), flight_new INT, pos BOOLEAN)
BEGIN
	DECLARE flight_old INT; -- Ospiterà il codice del vecchio volo
    DECLARE comp_old VARCHAR(3); -- Ospiterà la compagnia del vecchio volo
    DECLARE pers_par INT; -- Ospiterà il codice della persona
    DECLARE trav_par INT; -- Ospiterà il codice del viaggio
    DECLARE datanas_par DATE; -- Ospiterà la data di nascita del nuovo passeggero
	DECLARE eta INT; -- Ospiterà l'età del nuovo passeggero
	DECLARE nmagg INT; -- Indicherà il num. di maggiorenni membri del viaggio nel volo indicato
	DECLARE nbamb INT; -- Indicherà il num. di bambini membri del viaggio nel volo indicato
	DECLARE etcode_new CHAR(16); -- Ospiterà il nuovo etcode
	DECLARE flag BOOLEAN DEFAULT false; -- Serve per gestire un ciclo
	DECLARE importo_new DECIMAL(10, 2); -- Ospiterà l'adeguato importo del nuovo volo
    DECLARE vecchioimporto DECIMAL(10, 2); -- 
    DECLARE accumul DECIMAL(10, 2); -- SERVE PER IL CICLO
    DECLARE prevbigl CHAR(16); -- SERVE PER IL CICLO
	DECLARE rif_pag_par VARCHAR(10) DEFAULT NULL; -- Ospiterà l'eventuale riferimento di pagamento elettronico
  
	DECLARE errormsg VARCHAR(128) DEFAULT 'generico'; 
	DECLARE EXIT HANDLER FOR SQLEXCEPTION 
	BEGIN
		ROLLBACK;
		SET errormsg = CONCAT('Errore nella trans.: ', errormsg);
		SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = errormsg;
	END;
    
    START TRANSACTION;
    -- Controlli di validità
    IF (
		-- NOT EXISTS(SELECT * FROM `biglietti` WHERE `etcode` = etcode_old) OR
        NOT EXISTS(SELECT * FROM `voli` WHERE `flight_id` = flight_new)
    ) THEN 
		SET errormsg = 'indicare parametri validi';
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
    
    -- Acquisisco il codice del vecchio volo
    SELECT `volo` INTO flight_old -- 33
    FROM `biglietti`
    WHERE `etcode`=etcode_old;
    
    -- Bisogna controllare
    -- che il nuovo volo sia diverso 
    -- dal volo del biglietto fornito in input
	IF flight_old = flight_new THEN 
		SET errormsg = 'indicare un volo diverso da quello del biglietto fornito in input';
		SIGNAL SQLSTATE '45000';
	END IF;
    
    -- Bisogna controllare
    -- che il volo al quale si riferisce il vecchio bigl.
    -- non abbia data di partenza inferiore a sette giorni
    -- dalla data odierna e che non sia stato cancellato
    IF NOT EXISTS(
		SELECT * 
		FROM `voli`
        WHERE `flight_id`=flight_old AND
			  DATEDIFF(DATE(`sched`), CURDATE()) > 7 AND
              CURDATE() < DATE(`sched`) AND
              `status` <> 'cancellato'
	) THEN 
		SET errormsg = 'cambio volo non possibile';
		SIGNAL SQLSTATE '45000';
	END IF;
    
    -- Acquisisco la compagnia del vecchio volo
    SELECT `comp` INTO comp_old -- 'FR'
    FROM `voli`
    WHERE `flight_id`=flight_old;
    
    -- Bisogna controllare che il nuovo volo sia della stessa
    -- compagnia e che sia prenotabile
    IF NOT EXISTS
	(
		SELECT *
		FROM `voli` 
		WHERE `flight_id` = flight_new
		  AND `posti` > 0
		  AND DATE(`sched`) >= CURDATE()
		  AND (`status` = 'in orario' OR `status` = 'ritardo')
          AND `comp` = comp_old
	) THEN
		SET errormsg = 'volo non disponibile per il cambio';
		SIGNAL SQLSTATE '45000';
	END IF;
    
    -- Acquisisco il codice della persona
    -- e il codice del viaggio 
    -- SELECT `pass`, `viaggio` INTO pers_par, trav_par FROM `biglietti` WHERE `etcode`=etcode_old;
    SELECT `pass` INTO pers_par FROM `biglietti` WHERE `etcode`=etcode_old;
    SELECT `viaggio` INTO trav_par FROM `biglietti` WHERE `etcode`=etcode_old;
    
    -- Acquisisco la data di nascita e l'età
	SELECT `datanas` INTO datanas_par FROM `persone` WHERE `pers_id` = pers_par;
	SELECT TIMESTAMPDIFF(YEAR, datanas_par, CURDATE()) INTO eta;
    
	-- Se il nuovo passeggero è un bambino, devo verificare che
	-- i passeggeri maggiorenni membri del viaggio siano strettamente maggiori
	-- dei bambini, nel nuovo volo dato in input
	IF eta < 3 THEN
		SELECT COUNT(DISTINCT p.`pers_id`) INTO nmagg
		FROM `biglietti` b JOIN `persone` p ON b.`pass` = p.`pers_id`
		WHERE b.`viaggio` = trav_par AND b.`volo` = flight_new AND b.`valid` = true 
			AND TIMESTAMPDIFF(YEAR, p.`datanas`, CURDATE()) > 17
		GROUP BY p.`pers_id`;
        
		SELECT COUNT(DISTINCT p.`pers_id`) INTO nbamb
		FROM `biglietti` b JOIN `persone` p ON b.`pass` = p.`pers_id`
		WHERE b.`viaggio` = trav_par AND b.`volo` = flight_new AND b.`valid` = true 
			AND TIMESTAMPDIFF(YEAR, p.`datanas`, CURDATE()) < 3
		GROUP BY p.`pers_id`;
			
		IF (nmagg <= nbamb) THEN 
			SET errormsg = 'è accompagnabile al più un bambino per passeggero maggiorenne';
			SIGNAL SQLSTATE '45000';
		END IF;
  END IF;
    
  -- Tariffa intera
  IF eta >= 16 THEN
		SELECT v.`intero` INTO importo_new FROM `voli` v WHERE v.`flight_id` = flight_new;
  END IF;
    
  -- Tariffa ridotta
  IF eta < 16 AND eta >= 3 THEN
		SELECT v.`ridotto` INTO importo_new FROM `voli` v WHERE v.`flight_id` = flight_new;
  END IF;
  
  -- Recupero l'importo pagato in precedenza.
  -- Sarà uguale alla somma di tutte le conferme relative a biglietti
  -- per i quali esiste una modifica di cambio volo,
  -- più l’importo pagato per il biglietto dato in input per il quale non esiste modifica,
  -- dato che è valid
	SET prevbigl = etcode_old;
	SET accumul = 0;
	IF eta >= 3 THEN
		WHILE NOT flag DO
			SELECT `importo` INTO vecchioimporto FROM `conferme` WHERE `biglietto`=prevbigl;
			SET accumul = accumul + vecchioimporto;
			IF NOT EXISTS(SELECT * FROM `modifiche` WHERE `new_bigl`=prevbigl) THEN
				SET flag = true;
			ELSE
                SELECT `old_bigl` INTO prevbigl FROM `modifiche` WHERE `new_bigl`=prevbigl;
			END IF;
		END WHILE;
        SET flag = false;
        
        -- Dentro accumul ho l'importo pagato fin'ora.
        -- Quindi faccio la differenza con il nuovo volo.
		-- Se è negativa, la imposto a 0.
		SET importo_new = importo_new - accumul;
		IF importo_new < 0 THEN SET importo_new = 0; END IF;
	END IF;
  
	-- Qui, assumendo che il sistema di pagamento elettronico mediante pos
	-- sia interfacciato alla base di dati, si ottiene l'eventuale riferimento
	-- di pagamento elettronico.
	-- Per simulare ciò, uso un valore casuale.
	IF pos AND eta >= 3 AND importo_new > 0 THEN
		WHILE NOT flag DO
			SELECT LEFT(HEX(RANDOM_BYTES(8)), 10) INTO rif_pag_par;
			IF NOT EXISTS(SELECT * FROM `conferme` WHERE `rif_pag` = rif_pag_par) AND
			   NOT EXISTS(SELECT * FROM `modifiche` WHERE `rif_pag` = rif_pag_par)
			THEN
				SET flag = true;
			END IF;
		END WHILE;
	END IF;
	SET flag = false;

  -- Qui si assume che i parametri nome, cognome e datanas vengano passati all'API
  -- della compagnia aerea, che il posto venga prenotato e che essa ritorni l'etcode.
  -- Per simulare ciò, uso un valore casuale.
  WHILE NOT flag DO
    SET etcode_new = HEX(RANDOM_BYTES(8));
    IF NOT EXISTS(SELECT * FROM `biglietti` WHERE `etcode` = etcode_new) THEN
		  SET flag = true;
    END IF;
  END WHILE;
  
  -- Marcatura 'non-valid' del vecchio biglietto
  UPDATE `biglietti`
  SET `valid`=false
  WHERE `etcode`=etcode_old;
    
  -- Aggiunta del biglietto al database
  INSERT INTO `GestioneVoli`.`biglietti` (`etcode`,`valid`,`viaggio`,`volo`,`pass`)
  VALUES (etcode_new,true,trav_par,flight_new,pers_par);

  -- Aggiunta della fattura di conferma se il passeggero è pagante
  IF eta >= 3 THEN
		INSERT INTO `GestioneVoli`.`conferme` (`dataemis`,`importo`,`rif_pag`,`biglietto`)
		VALUES (CURDATE(),importo_new,rif_pag_par,etcode_new);
  END IF;
  
	-- Aggiunta della fattura di modifica. Il costo per il cambio del biglietto
	-- ha una tariffa base di 30 euro al quale viene aggiunto il 15% sull'importo
	-- pagato finora.
	SET importo_new = 30 + (accumul*15)/100;
	-- Simulo un nuovo rif_pag.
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
	VALUES (CURDATE(),importo_new,rif_pag_par,etcode_new,etcode_old,true);

	COMMIT;
END
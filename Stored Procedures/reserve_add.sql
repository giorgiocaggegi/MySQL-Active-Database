CREATE DEFINER=`root`@`localhost` PROCEDURE `reserve_add`(pers_par INT, flight_par INT, trav_par INT, pos BOOLEAN)
BEGIN
	DECLARE posti_att INT; -- Indicherà il numero attuale di posti disponibili del volo
    DECLARE datanas_par DATE; -- Ospiterà la data di nascita del nuovo passeggero
    DECLARE eta INT; -- Ospiterà l'età data di nascita del nuovo passeggero
    DECLARE nmagg INT; -- Indicherà il num. di maggiorenni membri del viaggio nel volo indicato
    DECLARE nbamb INT; -- Indicherà il num. di bambini membri del viaggio nel volo indicato
    DECLARE etcode_par CHAR(16); -- Ospiterà il nuovo etcode
    DECLARE flag BOOLEAN DEFAULT false; -- Serve per gestire un ciclo
    DECLARE importo_par DECIMAL(10, 2); -- Ospiterà l'adeguato importo
    DECLARE rif_pag_par VARCHAR(10) DEFAULT NULL; -- Ospiterà l'eventuale riferimento di pagamento elettronico
    DECLARE errormsg VARCHAR(128) DEFAULT 'generico'; -- Ospiterà il messaggio d'errore
    -- (_par sta per parameter)
    
    -- Se si verifica un errore nella transazione, viene annullato tutto
	DECLARE EXIT HANDLER FOR SQLEXCEPTION 
    BEGIN
        ROLLBACK;
        SELECT CONCAT('Errore nella trans.: ', errormsg) INTO errormsg;
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = errormsg;
    END;
    
	START TRANSACTION;
    
	-- Controlli di validità
    IF (
		NOT EXISTS(SELECT * FROM `viaggi` WHERE `trav_id` = trav_par) OR
        NOT EXISTS(SELECT * FROM `persone` WHERE `pers_id` = pers_par) OR
        NOT EXISTS(SELECT * FROM `voli` WHERE `flight_id` = flight_par)
    ) THEN 
		SET errormsg = 'indicare parametri validi';
		SIGNAL SQLSTATE '45000';
	END IF;
    
    -- Verifico se il volo ha posti disponibili e che non sia passato o cancellato
	IF NOT EXISTS(
		SELECT *
		FROM `voli`
		WHERE `flight_id` = flight_par
		  AND `posti` > 0
		  AND DATE(`sched`) >= CURDATE()
		  AND (`status` = 'in orario' OR `status` = 'ritardo')
		) THEN
        SET errormsg = 'volo non disponibile';
		SIGNAL SQLSTATE '45000';
    END IF;
    
    -- Verifico se il viaggio non è già inizializzato
	IF EXISTS(
		SELECT * 
        FROM `viaggi` 
        WHERE `trav_id` = trav_par AND `initialized`=true
        ) THEN
        SET errormsg = 'impossibile aggiungere biglietti ad un viaggio già inizializzato';
		SIGNAL SQLSTATE '45000';
	END IF;
    
    -- Acquisisco la data di nascita e l'età
    SELECT `datanas` INTO datanas_par FROM `persone` WHERE `pers_id` = pers_par;
    SELECT TIMESTAMPDIFF(YEAR, datanas_par, CURDATE()) INTO eta;
    
    -- Se il nuovo passeggero è un bambino, devo verificare che
    -- i passeggeri maggiorenni membri del viaggio siano strettamente maggiori
    -- dei bambini, nel volo del quale si sta cercando di comprare il biglietto
    IF eta < 3 THEN
		SELECT COUNT(DISTINCT p.`pers_id`) INTO nmagg
        FROM `biglietti` b JOIN `persone` p ON b.`pass` = p.`pers_id`
        WHERE b.`viaggio` = trav_par AND b.`volo` = flight_par AND b.`valid` = true
			AND TIMESTAMPDIFF(YEAR, p.`datanas`, CURDATE()) > 17
		GROUP BY p.`pers_id`;
        
        SELECT COUNT(DISTINCT p.`pers_id`) INTO nbamb
        FROM `biglietti` b JOIN `persone` p ON b.`pass` = p.`pers_id`
        WHERE b.`viaggio` = trav_par AND b.`volo` = flight_par AND b.`valid` = true
			AND TIMESTAMPDIFF(YEAR, p.`datanas`, CURDATE()) < 3
		GROUP BY p.`pers_id`;
        
		IF (nmagg <= nbamb) THEN 
			SET errormsg = 'è accompagnabile al più un bambino per passeggero maggiorenne';
			SIGNAL SQLSTATE '45000';
        END IF;
    END IF;
    
    -- Tariffa intera
    IF eta >= 16 THEN
		SELECT v.`intero` INTO importo_par FROM `voli` v WHERE v.`flight_id` = flight_par;
    END IF;
    
    -- Tariffa ridotta
    IF eta < 16 AND eta >= 3 THEN
		SELECT v.`ridotto` INTO importo_par FROM `voli` v WHERE v.`flight_id` = flight_par;
    END IF;
    
    -- Qui, assumendo che il sistema di pagamento elettronico mediante pos
    -- sia interfacciato alla base di dati, si ottiene l'eventuale riferimento
    -- di pagamento elettronico.
    -- Per simulare ciò, uso un valore casuale.
    IF pos AND eta >= 3 THEN
		WHILE NOT flag DO
			SELECT LEFT(HEX(RANDOM_BYTES(8)), 10) INTO rif_pag_par;
			IF NOT EXISTS(SELECT * FROM `conferme` WHERE `rif_pag` = rif_pag_par) THEN
				SET flag = true;
			END IF;
		END WHILE;
    END IF;
	SET flag = false;

    -- Qui si assume che i parametri nome, cognome e datanas vengano passati all'API
    -- della compagnia aerea, che il posto venga prenotato e che essa ritorni l'etcode.
    -- Per simulare ciò, uso un valore casuale.
    WHILE NOT flag DO
     SET etcode_par = HEX(RANDOM_BYTES(8));
     IF NOT EXISTS(SELECT * FROM `biglietti` WHERE `etcode` = etcode_par) THEN
		SET flag = true;
     END IF;
    END WHILE;
    
	-- Si assume che le ultime due azioni possano generare errori
    -- che facciano fallire la transazione
    
    -- Aggiunta del biglietto al database
    INSERT INTO `GestioneVoli`.`biglietti` (`etcode`,`valid`,`viaggio`,`volo`,`pass`)
    VALUES (etcode_par,true,trav_par,flight_par,pers_par);

    -- Aggiunta della fattura di conferma se il passeggero è pagante
    IF eta >= 3 THEN
		INSERT INTO `GestioneVoli`.`conferme` (`dataemis`,`importo`,`rif_pag`,`biglietto`)
		VALUES (CURDATE(),importo_par,rif_pag_par,etcode_par);
    END IF;
    
    COMMIT;
END
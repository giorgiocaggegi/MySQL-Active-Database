CREATE DEFINER=`root`@`localhost` PROCEDURE `initialize_travel`(trav_par INT)
BEGIN
	DECLARE errormsg VARCHAR(128);
    DECLARE EXIT HANDLER FOR SQLEXCEPTION 
    BEGIN
        ROLLBACK;
        SELECT CONCAT('Errore nella trans.: ', errormsg) INTO errormsg;
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = errormsg;
    END;
    
    START TRANSACTION;
	IF (
		NOT EXISTS(SELECT * FROM `viaggi` WHERE `trav_id` = trav_par)
    ) THEN 
		SET errormsg = 'Indicare parametro valido';
		SIGNAL SQLSTATE '45000';
	END IF;
    
	UPDATE `viaggi` SET `initialized` = true WHERE `trav_id` = trav_par;
    COMMIT;
END
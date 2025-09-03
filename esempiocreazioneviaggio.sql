-- Questa è una simulazione dell'ordine
-- con il quale vari statement vengono eseguiti
-- da un'interfaccia (sia grafica) messa a disposizione
-- all'operatore
START TRANSACTION;

INSERT INTO `GestioneVoli`.`viaggi` (`dataconf`,`cliente`)
VALUES (CURDATE(), 5); -- data, cliente

SET @nuovoviaggio = 0;
-- Viene impostata la variabile con il nuovo viaggio appena creato

-- intestatario del biglietto, volo, viaggio, tipo di pagamento
CALL `GestioneVoli`.`reserve_add`(5, 2, @nuovoviaggio, false);
CALL `GestioneVoli`.`reserve_add`(4, 2, @nuovoviaggio, true);
CALL `GestioneVoli`.`reserve_add`(50, 2, @nuovoviaggio, false);

CALL `GestioneVoli`.`initialize_travel`(@nuovoviaggio);

COMMIT;

-- Se qualche chiamata di una stored procedure
-- genera un errore, l'interfaccia non continua ad 
-- eseguire gli statement; annulla tutto con il comando
-- ROLLBACK.




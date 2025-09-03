-- MySQL dump 10.13  Distrib 9.1.0, for macos14 (arm64)
--
-- Host: localhost    Database: GestioneVoli
-- ------------------------------------------------------
-- Server version	9.1.0

/*!40101 SET @OLD_CHARACTER_SET_CLIENT=@@CHARACTER_SET_CLIENT */;
/*!40101 SET @OLD_CHARACTER_SET_RESULTS=@@CHARACTER_SET_RESULTS */;
/*!40101 SET @OLD_COLLATION_CONNECTION=@@COLLATION_CONNECTION */;
/*!50503 SET NAMES utf8mb4 */;
/*!40103 SET @OLD_TIME_ZONE=@@TIME_ZONE */;
/*!40103 SET TIME_ZONE='+00:00' */;
/*!40014 SET @OLD_UNIQUE_CHECKS=@@UNIQUE_CHECKS, UNIQUE_CHECKS=0 */;
/*!40014 SET @OLD_FOREIGN_KEY_CHECKS=@@FOREIGN_KEY_CHECKS, FOREIGN_KEY_CHECKS=0 */;
/*!40101 SET @OLD_SQL_MODE=@@SQL_MODE, SQL_MODE='NO_AUTO_VALUE_ON_ZERO' */;
/*!40111 SET @OLD_SQL_NOTES=@@SQL_NOTES, SQL_NOTES=0 */;

--
-- Table structure for table `aeroporti`
--

DROP TABLE IF EXISTS `aeroporti`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `aeroporti` (
  `iata_a` varchar(3) NOT NULL,
  `denom` varchar(45) DEFAULT NULL,
  `citta` varchar(45) NOT NULL,
  PRIMARY KEY (`iata_a`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `aeroporti`
--

LOCK TABLES `aeroporti` WRITE;
/*!40000 ALTER TABLE `aeroporti` DISABLE KEYS */;
INSERT INTO `aeroporti` VALUES ('AMS','','Amsterdam-Schipol'),('AUH','Zayer','Abu Dhabi'),('BCN','Josep Tarradellas','Barcelona-El Prat'),('BER','Willy Brandt','Berlin-Brandenburg'),('CDG','Charles de Gaulle','Paris'),('CIY','Pio La Torre','Comiso'),('CTA','Vincenzo Bellini','Catania-Fontanarossa'),('DAR','Julius Nyerere','Dar es Salaam'),('FCO','Leonardo Da Vinci','Roma-Fiumicino'),('FLR','Amerigo Vespucci','Firenze-Peretola'),('FZZ','Angelo Giusa','Ficarrazzi'),('GYD','Heyder Eliyer','Baku'),('HND','Haneda','Tokyo'),('JFK','John Fitzgerald Kennedy','New York City'),('KRP','Francesco Giuseppe Tripi','Carrapipi'),('LAX','','Los Angeles'),('LCY','','London-City'),('LGW','','London-Gatwick'),('LHR','','London-Heathrow'),('LIN','Enrico Forlanini','Milano-Linate'),('LIS','Humberto Delgado','Lisboa'),('LMP','','Lampedusa'),('MAD','Adolfo Suárez','Madrid-Barajas'),('MXP','Silvio Berlusconi','Milano-Malpensa'),('NYO','','Stockholm-Skavsta'),('PMO','Falcone e Borsellino','Palermo-Punta Raisi'),('PNL','Cap. Pil. Italo D\'Amico','Pantelleria'),('QIA','Edoardo Agnelli','Torino-Aeritalia'),('TPS','Vincenzo Florio','Trapani-Birgi'),('VCE','Marco Polo','Venezia-Tessera');
/*!40000 ALTER TABLE `aeroporti` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `biglietti`
--

DROP TABLE IF EXISTS `biglietti`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `biglietti` (
  `etcode` char(16) NOT NULL COMMENT 'immagazzinare il valore esadecimale dell etcode all’interno di un tipo BINARY farebbe ottenere migliori prestazioni, ma sarebbe necessario convertirlo ogni volta che bisogna visualizzarlo e l aumento di prestazioni non è significativo poiché non si tiene traccia di moltissimi biglietti',
  `valid` tinyint NOT NULL,
  `viaggio` int NOT NULL,
  `volo` int NOT NULL,
  `pass` int NOT NULL COMMENT 'La persona a cui è intestato il biglietto. Può essere passeggero o cliente. L intestatario delle fatture relative a questo biglietto sarà, in ogni caso, colui che risiede nel campo cliente del viaggio al quale si riferisce il biglietto',
  PRIMARY KEY (`etcode`),
  KEY `FK_viaggio_idx` (`viaggio`),
  KEY `FK_pass_idx` (`pass`),
  KEY `FK_volo` (`volo`),
  CONSTRAINT `FK_pass` FOREIGN KEY (`pass`) REFERENCES `persone` (`pers_id`) ON DELETE RESTRICT ON UPDATE RESTRICT,
  CONSTRAINT `FK_viaggio` FOREIGN KEY (`viaggio`) REFERENCES `viaggi` (`trav_id`) ON DELETE RESTRICT ON UPDATE RESTRICT,
  CONSTRAINT `FK_volo` FOREIGN KEY (`volo`) REFERENCES `voli` (`flight_id`) ON DELETE RESTRICT ON UPDATE RESTRICT
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `biglietti`
--

LOCK TABLES `biglietti` WRITE;
/*!40000 ALTER TABLE `biglietti` DISABLE KEYS */;
INSERT INTO `biglietti` VALUES ('13CD64C7B2CF7094',1,3,51,1),('15D3567B900BE803',1,2,47,8),('21A040CAD5FFA631',1,1,47,4),('2329F77BD62F2E54',0,3,33,1),('27E2A2B0CAE3C0E5',1,3,33,2),('53BDCB97CEF8CD65',0,3,47,1),('5EF723E0DAEC4DE2',0,3,33,3),('6DA74E02812690BE',1,2,47,4);
/*!40000 ALTER TABLE `biglietti` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `compagnie`
--

DROP TABLE IF EXISTS `compagnie`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `compagnie` (
  `iata_v` varchar(3) NOT NULL,
  `nomecom` varchar(45) NOT NULL,
  `api_key` varchar(128) NOT NULL,
  `commis` tinyint NOT NULL COMMENT 'è una percentuale',
  PRIMARY KEY (`iata_v`),
  CONSTRAINT `commis_ck` CHECK ((`commis` between 1 and 100))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `compagnie`
--

LOCK TABLES `compagnie` WRITE;
/*!40000 ALTER TABLE `compagnie` DISABLE KEYS */;
INSERT INTO `compagnie` VALUES ('AA','American Airgoes','2A4F6D8C-9B3E5A7D-1C0F8B6A-7D3E9C5B',9),('AZ','ITA Flightways','6F7D2E8B-9C3A-4F5A-B1D2-C7E8A9B4C5D6',10),('DL','Sigma Air Lines','67653465687JHGWDAU98743298JSHVJUD',8),('EK','Emirates Airwent','97FA3B2D-5C6E-8B1A-4D2C-3E7F8A9B0C5D',13),('FR','Bryanair','A1B2C3D4E5F60789ABCD1234EF567890',8),('IV','WindJet','8B9C7D2E-3A4F5B1D-6C7E8A9B-0D5F3C2A',2),('J2','Azerbaijan Airways','UYFG-7509-EFGH-5678-IJKL-90MN-OPQR',4),('LH','Lufthinsa','5F3D2E8B-9C7A4B1D-6C7E8A9B-0D5F3C2A',12),('TC','Tanzania Air','HJCSEIYKASBIUYAIUP857689',3),('U2','easyPlane','ABCDEF1234567890ABCDEF1234567890',5),('V7','Volotua','3C5D7E9B-1A4F6D8C-0B2E8A9B-7D3E5C6A',10),('VY','Vuelando Airlines','01234567-89AB-CDEF-0123-456789ABCDEF',6),('W6','FizzAir','3F9A1B7C-E6D2-4F5A-91CD-2E8B7F5A9C3D',7),('WSG','Wasaba Airlines','A9B8C7D6E5F4A3B2C1D0E9F8A7B6C5D4',10);
/*!40000 ALTER TABLE `compagnie` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `conferme`
--

DROP TABLE IF EXISTS `conferme`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `conferme` (
  `conf_id` int NOT NULL AUTO_INCREMENT,
  `dataemis` date NOT NULL COMMENT 'È ridondante poiché uguale alla data di conferma del viaggio. Ma dovrei fare due join per ottenerla e mi serve spesso nel calcolo delle commissioni',
  `importo` decimal(10,2) NOT NULL,
  `rif_pag` varchar(10) DEFAULT NULL,
  `biglietto` char(16) NOT NULL,
  PRIMARY KEY (`conf_id`),
  KEY `FK_biglietto_idx` (`biglietto`),
  CONSTRAINT `FK_biglietto` FOREIGN KEY (`biglietto`) REFERENCES `biglietti` (`etcode`) ON DELETE RESTRICT ON UPDATE RESTRICT
) ENGINE=InnoDB AUTO_INCREMENT=14 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `conferme`
--

LOCK TABLES `conferme` WRITE;
/*!40000 ALTER TABLE `conferme` DISABLE KEYS */;
INSERT INTO `conferme` VALUES (1,'2025-02-24',110.50,'5C78FB09F5','21A040CAD5FFA631'),(5,'2025-02-24',110.50,NULL,'6DA74E02812690BE'),(6,'2025-02-24',110.00,'39369F0F79','5EF723E0DAEC4DE2'),(7,'2025-02-24',110.00,'5C8321392F','27E2A2B0CAE3C0E5'),(11,'2025-02-24',0.00,NULL,'2329F77BD62F2E54'),(12,'2025-02-24',0.50,NULL,'53BDCB97CEF8CD65'),(13,'2025-02-24',689.50,'B71BBC9A01','13CD64C7B2CF7094');
/*!40000 ALTER TABLE `conferme` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `modifiche`
--

DROP TABLE IF EXISTS `modifiche`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `modifiche` (
  `edit_id` int NOT NULL AUTO_INCREMENT,
  `dataemis` date NOT NULL,
  `rif_pag` varchar(10) DEFAULT NULL,
  `importo` decimal(10,2) NOT NULL,
  `tipo` tinyint(1) NOT NULL COMMENT 'vero: cambio volo; falso: cambio nome',
  `notemod` varchar(1000) DEFAULT NULL,
  `old_bigl` char(16) NOT NULL,
  `new_bigl` char(16) NOT NULL,
  PRIMARY KEY (`edit_id`),
  KEY `FK_old_bigl_idx` (`old_bigl`),
  KEY `FK_new_bigl_idx` (`new_bigl`),
  CONSTRAINT `FK_new_bigl` FOREIGN KEY (`new_bigl`) REFERENCES `biglietti` (`etcode`) ON DELETE RESTRICT ON UPDATE RESTRICT,
  CONSTRAINT `FK_old_bigl` FOREIGN KEY (`old_bigl`) REFERENCES `biglietti` (`etcode`) ON DELETE RESTRICT ON UPDATE RESTRICT
) ENGINE=InnoDB AUTO_INCREMENT=4 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `modifiche`
--

LOCK TABLES `modifiche` WRITE;
/*!40000 ALTER TABLE `modifiche` DISABLE KEYS */;
INSERT INTO `modifiche` VALUES (1,'2025-02-24','FB0E913595',60.00,0,NULL,'5EF723E0DAEC4DE2','2329F77BD62F2E54'),(2,'2025-02-24',NULL,46.50,1,NULL,'2329F77BD62F2E54','53BDCB97CEF8CD65'),(3,'2025-02-24','B71BBC9A01',46.58,1,NULL,'53BDCB97CEF8CD65','13CD64C7B2CF7094');
/*!40000 ALTER TABLE `modifiche` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `persone`
--

DROP TABLE IF EXISTS `persone`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `persone` (
  `pers_id` int NOT NULL AUTO_INCREMENT,
  `cf` varchar(16) DEFAULT NULL,
  `nome` varchar(90) NOT NULL,
  `cognome` varchar(90) NOT NULL,
  `datanas` date NOT NULL,
  `tel` varchar(15) DEFAULT NULL,
  `email` varchar(64) DEFAULT NULL COMMENT 'sono email intestate a persone fisiche. difficilmente superano i 64 car',
  `c-p` tinyint(1) NOT NULL COMMENT 'vero->cliente; falso->passeggero',
  PRIMARY KEY (`pers_id`),
  UNIQUE KEY `cf_UNIQUE` (`cf`)
) ENGINE=InnoDB AUTO_INCREMENT=10 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `persone`
--

LOCK TABLES `persone` WRITE;
/*!40000 ALTER TABLE `persone` DISABLE KEYS */;
INSERT INTO `persone` VALUES (1,'PTNLSS84C08B782N','Alessandro','Potenza','1984-03-08','','',0),(2,'','Gonzalo','Bergessio','1984-07-20','','',0),(3,'MSCGSP79G22N283L','Giuseppe','Mascara','1979-08-22','3333133333','g.mascara@calciocatania.it',1),(4,'PRVNNZ02A15H175M','Nunzio','Privitera','2002-01-15','3477431234','nunzioprivitera@virgilio.it',1),(5,'CFLGTN84D04H175A','Gaetano','Crisafulli','1984-04-21','3511530987','crisafullicantieri@aol.com',1),(6,'PNTLSS84E45M111P','Alessia','Pantone','1986-05-05','3294845391','ceo@pantone.com',0),(7,'CFLCHR10E26B202K','Christian','Crisafulli','2010-05-26','','',0),(8,'CFLJNT22B11B202K','Jonathan','Crisafulli','2023-02-11','','',0),(9,NULL,'Salvatore','Pantone','2000-08-29',NULL,NULL,0);
/*!40000 ALTER TABLE `persone` ENABLE KEYS */;
UNLOCK TABLES;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
/*!50003 CREATE*/ /*!50017 DEFINER=`root`@`localhost`*/ /*!50003 TRIGGER `persone_BEFORE_INSERT` BEFORE INSERT ON `persone` FOR EACH ROW BEGIN
	DECLARE eta INT;
    SET eta = TIMESTAMPDIFF(YEAR, new.`datanas`, CURDATE());
    IF new.`c-p` = true THEN
		IF eta < 16 THEN 
			SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Un cliente deve avere almeno 16 anni';
		END IF;
    
		IF ISNULL(new.`email`) OR ISNULL(new.`tel`) OR ISNULL(new.`cf`) OR
          new.`email`='' OR new.`tel`='' OR new.`cf`=''
        THEN
			SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Popolare email, tel e cod. fisc. se viene aggiunto un cliente';
		ELSE 
			IF NOT REGEXP_LIKE(new.`email`, '^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$')
			THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Email non valida';
            END IF;
            
            IF NOT REGEXP_LIKE(new.`tel`, '^(\\+?[0-9]+)$')
			THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Telefono non valido';
            -- un telefono valido è + seguito da numeri o solo numeri
            END IF;
		END IF;
	END IF;
END */;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
/*!50003 CREATE*/ /*!50017 DEFINER=`root`@`localhost`*/ /*!50003 TRIGGER `persone_BEFORE_UPDATE` BEFORE UPDATE ON `persone` FOR EACH ROW BEGIN
	-- Considero che ON UPDATE di biglietti su pass che si riferisce
    -- a pers_is è impostato su RESTRICT.
	-- Devo prevenire che possano essere effettuate modifiche
    -- su nome, cognome o data di nascita se esistono biglietti futuri
    -- intestati alla persona
    DECLARE eta INT;
    
	IF new.`nome` <> old.`nome`OR new.`cognome` <> old.`cognome`OR new.`datanas` <> old.`datanas` THEN
       IF EXISTS(SELECT * 
				FROM `biglietti` b JOIN `voli` v ON v.`flight_id` = b.`volo`
                WHERE b.`pass` = new.`pers_id`
					AND (v.`status`='in orario' OR v.`status`='ritardo')
		  ) THEN
          SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'modifica non permessa';
		END IF;
	END IF;
    
    -- Non è possibile passare da cliente a passeggero
    -- se ci sono viaggi intestati
    IF (old.`c-p`) AND (NOT new.`c-p`) THEN
       IF EXISTS(SELECT * 
				FROM `viaggi` v
                WHERE v.`cliente` = new.`pers_id`
		  ) THEN
          SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'modifica non permessa';
		END IF;
	END IF;
    
    -- Se il nuovo record è cliente, devo verificare i criteri non null
    SET eta = TIMESTAMPDIFF(YEAR, new.`datanas`, CURDATE());
    IF new.`c-p` = true THEN
		IF eta < 16 THEN 
			SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Un cliente deve avere almeno 16 anni';
		END IF;
    
		IF ISNULL(new.`email`) OR ISNULL(new.`tel`) OR ISNULL(new.`cf`)  OR
          new.`email`='' OR new.`tel`='' OR new.`cf`=''
        THEN
			SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Popolare email, tel e cod. fisc. se viene aggiunto un cliente';
		ELSE 
			IF NOT REGEXP_LIKE(new.`email`, '^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$')
			THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Email non valida';
            END IF;
            
            IF NOT REGEXP_LIKE(new.`tel`, '^(\\+?[0-9]+)$')
			THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Telefono non valido';
            -- un telefono valido è + seguito da numeri o solo numeri
            END IF;
		END IF;
	END IF;
END */;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;

--
-- Table structure for table `viaggi`
--

DROP TABLE IF EXISTS `viaggi`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `viaggi` (
  `trav_id` int NOT NULL AUTO_INCREMENT,
  `dataconf` date NOT NULL,
  `noteviaggio` varchar(2000) DEFAULT NULL COMMENT 'Se il valore è nullo, VARCHAR non spreca lo spazio non usato',
  `initialized` tinyint(1) NOT NULL DEFAULT '0',
  `cliente` int NOT NULL,
  PRIMARY KEY (`trav_id`),
  KEY `cliente_idx` (`cliente`),
  CONSTRAINT `FK_cliente` FOREIGN KEY (`cliente`) REFERENCES `persone` (`pers_id`) ON DELETE RESTRICT ON UPDATE RESTRICT
) ENGINE=InnoDB AUTO_INCREMENT=4 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `viaggi`
--

LOCK TABLES `viaggi` WRITE;
/*!40000 ALTER TABLE `viaggi` DISABLE KEYS */;
INSERT INTO `viaggi` VALUES (1,'2025-02-23',NULL,1,4),(2,'2025-02-24',NULL,1,4),(3,'2025-02-24',NULL,1,3);
/*!40000 ALTER TABLE `viaggi` ENABLE KEYS */;
UNLOCK TABLES;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
/*!50003 CREATE*/ /*!50017 DEFINER=`root`@`localhost`*/ /*!50003 TRIGGER `viaggi_BEFORE_INSERT` BEFORE INSERT ON `viaggi` FOR EACH ROW BEGIN
	DECLARE `tipo` BOOLEAN;
    SELECT `c-p` INTO `tipo` FROM `persone` p WHERE p.`pers_id` = new.`cliente`;
    IF (NOT(`tipo`)) THEN 
		SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'colui che prenota un viaggio deve essere cliente';
	END IF;
    SET new.`dataconf` = CURDATE();
    SET new.`initialized` = false;
END */;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;

--
-- Table structure for table `voli`
--

DROP TABLE IF EXISTS `voli`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `voli` (
  `flight_id` int NOT NULL AUTO_INCREMENT,
  `code` varchar(6) NOT NULL,
  `sched` datetime NOT NULL COMMENT 'data e orario schedulati',
  `eff` datetime NOT NULL COMMENT 'data e orari effettivi, che possono subire variazioni',
  `status` varchar(10) NOT NULL DEFAULT 'in orario',
  `posti` smallint NOT NULL COMMENT 'la disponibilità rimanente',
  `intero` decimal(10,2) NOT NULL COMMENT 'prezzo intero',
  `ridotto` decimal(10,2) NOT NULL COMMENT 'prezzo per passeggeri dai 3 ai 16 anni',
  `part` varchar(3) NOT NULL COMMENT 'aeroporto di partenza',
  `dest` varchar(3) NOT NULL COMMENT 'aeroporto di arrivo',
  `comp` varchar(3) NOT NULL COMMENT 'compagnia aerea che opera il volo',
  PRIMARY KEY (`flight_id`),
  KEY `FK_comp_idx` (`comp`),
  KEY `FK_part_idx` (`part`),
  KEY `FK_dest_idx` (`dest`),
  CONSTRAINT `FK_comp` FOREIGN KEY (`comp`) REFERENCES `compagnie` (`iata_v`) ON DELETE RESTRICT ON UPDATE RESTRICT,
  CONSTRAINT `FK_dest` FOREIGN KEY (`dest`) REFERENCES `aeroporti` (`iata_a`) ON DELETE RESTRICT ON UPDATE RESTRICT,
  CONSTRAINT `FK_part` FOREIGN KEY (`part`) REFERENCES `aeroporti` (`iata_a`) ON DELETE RESTRICT ON UPDATE RESTRICT,
  CONSTRAINT `CK_status` CHECK ((`status` in (_utf8mb4'in orario',_utf8mb4'ritardo',_utf8mb4'cancellato',_utf8mb4'decollato',_utf8mb4'atterrato')))
) ENGINE=InnoDB AUTO_INCREMENT=52 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `voli`
--

LOCK TABLES `voli` WRITE;
/*!40000 ALTER TABLE `voli` DISABLE KEYS */;
INSERT INTO `voli` VALUES (1,'123','2025-01-15 10:30:00','2025-01-15 12:30:00','cancellato',0,120.50,85.30,'CTA','AMS','W6'),(2,'789','2025-01-20 08:45:00','2025-01-20 09:45:00','cancellato',25,99.99,75.99,'BCN','FCO','FR'),(3,'345','2025-02-10 15:20:00','2025-02-10 15:20:00','atterrato',0,150.00,110.00,'LHR','LIN','AZ'),(4,'901','2023-12-05 07:10:00','2023-12-05 07:10:00','atterrato',40,200.00,150.00,'MXP','JFK','EK'),(5,'567','2025-05-18 13:30:00','2025-02-18 13:50:00','atterrato',0,135.75,99.99,'LGW','LIS','U2'),(6,'112','2023-11-25 06:45:00','2023-11-26 06:45:00','atterrato',5,80.00,60.00,'MAD','BCN','IV'),(7,'445','2025-01-12 09:00:00','2025-01-12 09:00:00','atterrato',0,175.25,140.25,'CDG','FCO','VY'),(8,'778','2025-02-05 16:10:00','2025-02-05 16:10:00','cancellato',35,99.50,70.00,'CTA','LCY','WSG'),(9,'223','2023-10-30 18:20:00','2023-10-30 18:20:00','atterrato',0,220.00,180.00,'JFK','HND','LH'),(10,'556','2025-01-08 12:50:00','2025-01-08 12:50:00','atterrato',0,105.00,85.00,'LIN','CTA','J2'),(11,'998','2024-03-25 10:30:00','2024-03-25 11:30:00','atterrato',0,125.00,95.00,'AMS','CDG','AA'),(12,'332','2024-04-10 08:15:00','2024-04-10 08:15:00','atterrato',20,140.99,110.50,'BCN','PMO','DL'),(13,'667','2024-04-20 14:40:00','2024-04-20 14:40:00','atterrato',0,175.75,140.25,'JFK','BER','V7'),(14,'554','2024-05-05 07:30:00','2024-05-05 07:30:00','cancellato',50,130.50,100.75,'LHR','LMP','TC'),(15,'123','2024-03-12 06:10:00','2024-03-12 16:00:00','cancellato',0,110.25,80.75,'MAD','LAX','W6'),(16,'456','2024-04-02 17:55:00','2024-04-02 17:55:00','cancellato',10,95.00,75.00,'CDG','FZZ','FR'),(17,'789','2024-05-18 09:40:00','2024-05-18 09:40:00','atterrato',0,160.00,130.00,'FCO','DAR','AZ'),(18,'321','2024-06-25 15:30:00','2024-06-25 15:30:00','atterrato',25,200.00,150.00,'LCY','KRP','EK'),(19,'654','2024-07-08 11:15:00','2024-07-08 11:15:00','atterrato',0,120.50,90.50,'LIN','GYD','U2'),(20,'987','2024-08-12 20:00:00','2024-08-12 21:00:00','atterrato',30,175.00,140.00,'LIS','QIA','IV'),(21,'741','2024-03-22 07:10:00','2024-03-22 07:10:00','atterrato',0,140.75,110.25,'CTA','LGW','VY'),(22,'963','2024-04-30 13:20:00','2024-04-30 14:45:00','atterrato',20,105.50,80.50,'MXP','TPS','WSG'),(23,'159','2024-06-15 19:45:00','2024-06-15 19:45:00','cancellato',0,190.25,150.00,'CTA','PMO','LH'),(24,'258','2024-07-28 05:30:00','2024-07-28 09:10:00','atterrato',0,110.00,85.00,'VCE','CTA','J2'),(25,'852','2024-09-10 16:50:00','2024-09-10 16:50:00','cancellato',45,125.50,95.50,'NYO','CTA','AA'),(26,'234','2025-03-15 12:45:00','2025-03-15 14:45:00','ritardo',0,130.00,99.50,'LIS','AMS','FR'),(27,'678','2025-04-20 08:30:00','2025-04-20 08:30:00','in orario',10,99.99,75.99,'CTA','FCO','AZ'),(28,'890','2025-05-10 15:10:00','2025-05-10 15:10:00','in orario',0,180.00,140.00,'LHR','LIN','EK'),(29,'456','2025-06-05 07:55:00','2025-06-05 07:55:00','in orario',40,210.50,160.75,'MXP','JFK','U2'),(30,'321','2025-07-22 13:20:00','2025-07-22 13:20:00','in orario',0,125.75,99.99,'LGW','LIS','IV'),(31,'147','2025-08-30 09:10:00','2025-08-30 09:10:00','in orario',5,85.00,65.50,'MAD','BCN','VY'),(32,'963','2025-09-12 17:25:00','2025-09-12 17:55:00','ritardo',0,195.00,155.00,'CDG','FCO','WSG'),(33,'852','2025-10-05 10:45:00','2025-10-05 10:45:00','in orario',30,110.00,80.50,'CTA','LCY','LH'),(34,'357','2025-11-18 18:10:00','2025-11-18 18:10:00','in orario',0,225.50,185.25,'JFK','HND','J2'),(35,'951','2025-12-22 12:30:00','2025-12-22 12:30:00','in orario',0,108.00,85.00,'LIN','CTA','AA'),(36,'753','2025-12-25 11:00:00','2025-12-25 11:00:00','in orario',0,140.75,110.50,'AMS','CDG','DL'),(37,'258','2025-12-28 07:15:00','2025-12-28 07:15:00','in orario',20,170.99,135.50,'BCN','PMO','V7'),(38,'654','2025-12-30 16:40:00','2025-12-30 16:40:00','in orario',0,185.75,150.25,'JFK','BER','TC'),(39,'852','2025-12-31 09:30:00','2025-12-31 09:30:00','in orario',50,120.50,95.75,'LHR','LMP','W6'),(40,'456','2026-01-05 08:20:00','2026-01-05 08:20:00','in orario',0,115.25,90.75,'MAD','LAX','FR'),(41,'951','2026-01-12 19:55:00','2026-01-12 19:55:00','in orario',10,100.00,80.00,'CDG','FZZ','AZ'),(42,'159','2026-01-18 09:40:00','2026-01-18 09:40:00','in orario',0,170.00,135.00,'FCO','DAR','EK'),(43,'357','2026-01-25 15:30:00','2026-01-25 15:30:00','in orario',25,195.00,155.00,'LCY','KRP','U2'),(44,'654','2026-01-28 11:15:00','2026-01-28 11:15:00','in orario',0,125.50,95.50,'LIN','GYD','IV'),(45,'147','2026-02-01 20:00:00','2026-02-01 20:00:00','in orario',30,180.00,140.00,'LIS','QIA','VY'),(46,'369','2025-02-28 07:10:00','2025-02-28 09:10:00','ritardo',0,145.75,115.25,'CTA','LGW','WSG'),(47,'741','2025-04-02 18:55:00','2025-04-02 19:55:00','ritardo',20,110.50,85.50,'MXP','TPS','LH'),(48,'258','2025-12-15 19:45:00','2025-12-16 19:45:00','ritardo',0,190.25,150.00,'CTA','PMO','J2'),(49,'963','2025-03-01 05:30:00','2025-03-01 06:30:00','ritardo',0,115.00,90.00,'VCE','CTA','AA'),(50,'776','2024-04-02 17:55:00','2024-04-02 18:55:00','cancellato',10,95.00,75.00,'LAX','FZZ','FR'),(51,'553','2025-07-02 17:55:00','2025-07-02 17:55:00','in orario',11,800.00,400.00,'LIS','LIN','LH');
/*!40000 ALTER TABLE `voli` ENABLE KEYS */;
UNLOCK TABLES;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
/*!50003 CREATE*/ /*!50017 DEFINER=`root`@`localhost`*/ /*!50003 TRIGGER `voli_BEFORE_INSERT` BEFORE INSERT ON `voli` FOR EACH ROW BEGIN
	IF new.`part` = new.`dest` THEN
		SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'partenza e destinazione devono essere differenti';
	END IF;
    -- è possibile che il timestamp dell'orario effettivo sia
    -- maggiore di quello dell'orario schedulato,
    -- ma si assume che il sistema internazionale
    -- dei voli eviti le ambiguità, poiché le prossime righe
    -- assicurano che in uno stesso giorno estratto da sched
    -- non possono esistere
    -- due voli con la stessa coppia (compagnia, codice)
    IF EXISTS (
		SELECT * FROM `voli` v 
		WHERE v.`comp` = new.`comp` 
		AND v.`code` = new.`code`
        AND DATE(v.`sched`) = DATE(new.`sched`)
		) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'volo con coppia (comp, code) già presente nella data inserita';
	END IF;
END */;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!40103 SET TIME_ZONE=@OLD_TIME_ZONE */;

/*!40101 SET SQL_MODE=@OLD_SQL_MODE */;
/*!40014 SET FOREIGN_KEY_CHECKS=@OLD_FOREIGN_KEY_CHECKS */;
/*!40014 SET UNIQUE_CHECKS=@OLD_UNIQUE_CHECKS */;
/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
/*!40101 SET CHARACTER_SET_RESULTS=@OLD_CHARACTER_SET_RESULTS */;
/*!40101 SET COLLATION_CONNECTION=@OLD_COLLATION_CONNECTION */;
/*!40111 SET SQL_NOTES=@OLD_SQL_NOTES */;

-- Dump completed on 2025-02-24 23:32:01

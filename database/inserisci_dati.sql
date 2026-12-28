-- =====================================================================
--  DATI DI ESEMPIO (basati sulle personas)
--  Password di tutti gli utenti: "password"
-- =====================================================================

INSERT INTO localita (nome, provincia) VALUES
 ('Cesena','FC'), ('Forlì','FC'), ('Faenza','RA'), ('Rimini','RN'), ('Ravenna','RA');

-- Password di tutti gli utenti di prova: password
INSERT INTO utente (nome, cognome, email, password_hash, ruolo, corso_studio, id_localita) VALUES
 ('Giacomo','Rossi','giacomo.rossi@studio.unibo.it','$2y$10$92IXUNpkjO0rOQ5byMi.Ye4oKoEa3Ro9llC/.og/at2.uheWG/igi','studente','Ingegneria e Scienze Informatiche',1),
 ('Giulio','Bianchi','giulio.bianchi@studio.unibo.it','$2y$10$92IXUNpkjO0rOQ5byMi.Ye4oKoEa3Ro9llC/.og/at2.uheWG/igi','studente','Ingegneria Biomedica',2),
 ('Elisa','Verdi','elisa.verdi@studio.unibo.it','$2y$10$92IXUNpkjO0rOQ5byMi.Ye4oKoEa3Ro9llC/.og/at2.uheWG/igi','studente','Psicologia',3),
 ('Alessandro','Neri','alessandro.neri@unibo.it','$2y$10$92IXUNpkjO0rOQ5byMi.Ye4oKoEa3Ro9llC/.og/at2.uheWG/igi','gestore',NULL,1),
 ('Marco','Gialli','marco.gialli@studio.unibo.it','$2y$10$92IXUNpkjO0rOQ5byMi.Ye4oKoEa3Ro9llC/.og/at2.uheWG/igi','studente','Architettura',3),
 ('Claudio','Riva','claudio.riva@studio.unibo.it','$2y$10$92IXUNpkjO0rOQ5byMi.Ye4oKoEa3Ro9llC/.og/at2.uheWG/igi','studente','Ingegneria e Scienze Informatiche',4);

INSERT INTO veicolo (id_utente, targa) VALUES
 (1,'GA123BC'),
 (2,'GB456DE'),
 (5,'GC789FG'),
 (6,'LM789NO');

INSERT INTO zona (nome, descrizione, capienza_indicativa) VALUES
 ('Zona 1','Zona lato Nord',35),
 ('Zona 2','Zona lato Est',35),
 ('Zona 3','Zona lato Ovest',35),
 ('Zona 4','Zona lato Sud',35);

/*CALL rigenera_demo();*/

INSERT INTO avviso (id_gestore, titolo, testo, tipo, affollamento, valido_dal, valido_al) VALUES
 (4,'Open day','Domani open day: parcheggio molto affollato dalle 8:00. Si consiglia di arrivare in anticipo.',
  'evento','molto_alto', CURDATE() + INTERVAL 1 DAY + INTERVAL 7 HOUR, CURDATE() + INTERVAL 1 DAY + INTERVAL 18 HOUR),
 (4,'Sessione di laurea','Zona 2 riservata agli ospiti della sessione di laurea.',
  'chiusura_zona','alto', CURDATE() + INTERVAL 7 DAY + INTERVAL 8 HOUR, CURDATE() + INTERVAL 7 DAY + INTERVAL 14 HOUR);
INSERT INTO avviso_zona VALUES (2,2);

INSERT INTO passaggio (id_autista, id_localita, direzione, data_ora, posti_liberi, note) VALUES
 (5,3,'andata',  CURDATE() + INTERVAL 2 DAY + INTERVAL 7 HOUR + INTERVAL 45 MINUTE, 2, 'Parto dalla stazione'),
 (5,3,'ritorno', CURDATE() + INTERVAL 2 DAY + INTERVAL 17 HOUR, 3, NULL),
 (2,2,'andata',  CURDATE() + INTERVAL 2 DAY + INTERVAL 8 HOUR, 1, NULL);

INSERT INTO interesse_passaggio (id_passaggio, id_utente) VALUES
 (1,3),
 (2,3);

INSERT INTO segnalazione_blocco (id_segnalante, targa_segnalata, id_veicolo, id_zona, stato, creata_il) VALUES
 (2,'GA123BC',1,1,'da_verificare', NOW() - INTERVAL 20 MINUTE),
 (3,'FG456HI',NULL,NULL,'non_trovata', NOW() - INTERVAL 50 MINUTE),
 (1,'LM789NO',4,3,'confermata', NOW() - INTERVAL 2 DAY),
 (6,'GB456DE',2,1,'falsa', NOW() - INTERVAL 3 DAY);

INSERT INTO notifica (id_utente, tipo, id_riferimento, testo) VALUES
 (1,'blocco',1,'La tua auto in Zona 1 sta bloccando un altro veicolo.'),
 (1,'avviso',1,'Domani open day: parcheggio molto affollato.'),
 (2,'avviso',1,'Domani open day: parcheggio molto affollato.'),
 (5,'interesse_passaggio',1,'Elisa Verdi è interessata al tuo passaggio Faenza → Campus.');

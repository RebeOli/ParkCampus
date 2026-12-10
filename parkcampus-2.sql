-- =====================================================================
--  ParkCampus – schema del database
--  Corso di Tecnologie Web – A.A. 2026/2027
--  DBMS: MariaDB 10.x (XAMPP + phpMyAdmin) / MySQL 8
-- =====================================================================
--  Regole applicative da far rispettare in PHP (non garantite dal DB):
--   - una sola sosta attiva (fine IS NULL) per utente
--   - targhe salvate in maiuscolo e senza spazi
--   - chi pubblica un passaggio non può dichiararsi interessato al proprio
--   - sospensione account: aggiornare utente.stato e inserire il
--     provvedimento nella stessa transazione
-- =====================================================================

DROP DATABASE IF EXISTS parkcampus;
CREATE DATABASE parkcampus CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
USE parkcampus;

-- ---------------------------------------------------------------------
--  1. UTENTI E VEICOLI
-- ---------------------------------------------------------------------

-- Località di partenza/arrivo dei passaggi, gestite dal gestore.
-- Tabella separata così la ricerca "passaggi da Faenza" è un filtro esatto.
CREATE TABLE localita (
    id_localita   INT AUTO_INCREMENT PRIMARY KEY,
    nome          VARCHAR(80)  NOT NULL,
    provincia     CHAR(2)      NOT NULL,
    UNIQUE (nome, provincia)
) ENGINE=InnoDB;

-- Studenti e gestori. Solo email istituzionali (fiducia: scenario 3).
CREATE TABLE utente (
    id_utente          INT AUTO_INCREMENT PRIMARY KEY,
    nome               VARCHAR(50)  NOT NULL,
    cognome            VARCHAR(50)  NOT NULL,
    email              VARCHAR(120) NOT NULL UNIQUE,
    password_hash      VARCHAR(255) NOT NULL,           -- password_hash() di PHP
    ruolo              ENUM('studente','gestore') NOT NULL DEFAULT 'studente',
    corso_studio       VARCHAR(100) NULL,
    id_localita        INT NULL,                         -- località di provenienza
    stato              ENUM('attivo','sospeso') NOT NULL DEFAULT 'attivo',
    data_registrazione DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT fk_utente_localita FOREIGN KEY (id_localita)
        REFERENCES localita(id_localita) ON DELETE SET NULL,
    CONSTRAINT chk_email_unibo CHECK (email LIKE '%@studio.unibo.it' OR email LIKE '%@unibo.it')
) ENGINE=InnoDB;

-- Un utente può registrare più auto. La targa serve a recapitare la
-- segnalazione di blocco al proprietario SENZA mostrarne nome o contatti.
CREATE TABLE veicolo (
    id_veicolo   INT AUTO_INCREMENT PRIMARY KEY,
    id_utente    INT NOT NULL,
    targa        VARCHAR(10) NOT NULL UNIQUE,            -- es. AB123CD
    CONSTRAINT fk_veicolo_utente FOREIGN KEY (id_utente)
        REFERENCES utente(id_utente) ON DELETE CASCADE
) ENGINE=InnoDB;

-- ---------------------------------------------------------------------
--  2. PARCHEGGIO: ZONE, SEGNALAZIONI DI STATO, SOSTE
-- ---------------------------------------------------------------------

CREATE TABLE zona (
    id_zona              INT AUTO_INCREMENT PRIMARY KEY,
    nome                 VARCHAR(50)  NOT NULL UNIQUE,   -- "Zona 1" ... "Zona 4"
    descrizione          VARCHAR(255) NULL,
    capienza_indicativa  SMALLINT UNSIGNED NULL,         -- stima: l'app non conta i posti
    stato                ENUM('aperta','chiusa') NOT NULL DEFAULT 'aperta'
) ENGINE=InnoDB;

-- Segnalazioni "crowd" sullo stato di una zona (scenario 1).
-- Lo stato mostrato = media pesata delle segnalazioni degli ultimi 30
-- minuti: permette di dire "aggiornato 5 min fa da 3 persone".
CREATE TABLE aggiornamento_zona (
    id_aggiornamento INT AUTO_INCREMENT PRIMARY KEY,
    id_zona          INT NOT NULL,
    id_utente        INT NOT NULL,
    livello          ENUM('libera','quasi_piena','piena') NOT NULL,
    creato_il        DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT fk_agg_zona   FOREIGN KEY (id_zona)   REFERENCES zona(id_zona)     ON DELETE CASCADE,
    CONSTRAINT fk_agg_utente FOREIGN KEY (id_utente) REFERENCES utente(id_utente) ON DELETE CASCADE,
    INDEX idx_agg_zona_data (id_zona, creato_il)
) ENGINE=InnoDB;

-- "Ho parcheggiato in Zona 2, penso di uscire alle 14" (schermata
-- Parcheggia ora). Il form inserisce una sosta e un aggiornamento_zona.
-- Le soste con uscita prevista vicina generano le "auto in uscita",
-- senza promettere che il posto sarà disponibile.
CREATE TABLE sosta (
    id_sosta         INT AUTO_INCREMENT PRIMARY KEY,
    id_utente        INT NOT NULL,
    id_zona          INT NOT NULL,
    inizio           DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    uscita_prevista  DATETIME NULL,                      -- facoltativa
    fine             DATETIME NULL,                      -- NULL = sosta in corso
    CONSTRAINT fk_sosta_utente FOREIGN KEY (id_utente) REFERENCES utente(id_utente) ON DELETE CASCADE,
    CONSTRAINT fk_sosta_zona   FOREIGN KEY (id_zona)   REFERENCES zona(id_zona),
    CONSTRAINT chk_sosta_date  CHECK (uscita_prevista IS NULL OR uscita_prevista > inizio),
    INDEX idx_sosta_zona_attiva (id_zona, fine, uscita_prevista),
    INDEX idx_sosta_utente (id_utente, fine)
) ENGINE=InnoDB;

-- ---------------------------------------------------------------------
--  3. SEGNALAZIONI DI BLOCCO (scenari 2 e 4)
-- ---------------------------------------------------------------------

-- Chi segnala indica la targa dell'auto che lo blocca. Se la targa è
-- registrata (id_veicolo valorizzato) il sistema notifica il proprietario;
-- nessuno dei due vede l'identità dell'altro.
-- Stati usati nell'area gestore:
--   da_verificare  -> segnalazione inviata, in attesa di controllo
--   non_trovata    -> targa non registrata, nessuna notifica inviata
--   confermata     -> il gestore la ritiene veritiera
--   falsa          -> il gestore la ritiene infondata (conta nello storico)
-- "Sospetta" non è uno stato salvato: si calcola dal numero di
-- segnalazioni ricevute (vista v_segnalazioni_gestore).
CREATE TABLE segnalazione_blocco (
    id_segnalazione  INT AUTO_INCREMENT PRIMARY KEY,
    id_segnalante    INT NOT NULL,
    targa_segnalata  VARCHAR(10) NOT NULL,
    id_veicolo       INT NULL,
    id_zona          INT NULL,                           -- zona della sosta del segnalante, se nota
    stato            ENUM('da_verificare','non_trovata','confermata','falsa')
                     NOT NULL DEFAULT 'da_verificare',
    creata_il        DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    id_gestore       INT NULL,                           -- chi l'ha verificata
    verificata_il    DATETIME NULL,
    nota_gestore     VARCHAR(255) NULL,
    CONSTRAINT fk_segn_segnalante FOREIGN KEY (id_segnalante) REFERENCES utente(id_utente)   ON DELETE CASCADE,
    CONSTRAINT fk_segn_veicolo    FOREIGN KEY (id_veicolo)    REFERENCES veicolo(id_veicolo) ON DELETE SET NULL,
    CONSTRAINT fk_segn_zona       FOREIGN KEY (id_zona)       REFERENCES zona(id_zona)       ON DELETE SET NULL,
    CONSTRAINT fk_segn_gestore    FOREIGN KEY (id_gestore)    REFERENCES utente(id_utente)   ON DELETE SET NULL,
    INDEX idx_segn_segnalante (id_segnalante, creata_il),
    INDEX idx_segn_stato (stato, creata_il)
) ENGINE=InnoDB;

-- ---------------------------------------------------------------------
--  4. AVVISI DEL GESTORE (scenari 2 e 4)
-- ---------------------------------------------------------------------

CREATE TABLE avviso (
    id_avviso      INT AUTO_INCREMENT PRIMARY KEY,
    id_gestore     INT NOT NULL,
    titolo         VARCHAR(120) NOT NULL,
    testo          VARCHAR(500) NOT NULL,
    tipo           ENUM('evento','chiusura_zona','lavori','informazione') NOT NULL,
    affollamento   ENUM('normale','alto','molto_alto') NOT NULL DEFAULT 'normale',
    valido_dal     DATETIME NOT NULL,
    valido_al      DATETIME NOT NULL,
    pubblicato_il  DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT fk_avviso_gestore FOREIGN KEY (id_gestore) REFERENCES utente(id_utente),
    CONSTRAINT chk_avviso_date CHECK (valido_al > valido_dal),
    INDEX idx_avviso_validita (valido_dal, valido_al)
) ENGINE=InnoDB;

-- Zone coinvolte da un avviso (N:M): es. lavori nella Zona 1 e 2.
-- Per una chiusura immediata il gestore usa invece zona.stato = 'chiusa'.
CREATE TABLE avviso_zona (
    id_avviso  INT NOT NULL,
    id_zona    INT NOT NULL,
    PRIMARY KEY (id_avviso, id_zona),
    CONSTRAINT fk_az_avviso FOREIGN KEY (id_avviso) REFERENCES avviso(id_avviso) ON DELETE CASCADE,
    CONSTRAINT fk_az_zona   FOREIGN KEY (id_zona)   REFERENCES zona(id_zona)     ON DELETE CASCADE
) ENGINE=InnoDB;

-- ---------------------------------------------------------------------
--  5. BACHECA DEI PASSAGGI (scenario 3)
-- ---------------------------------------------------------------------

-- Nessuna prenotazione e nessun pagamento: chi guida pubblica il viaggio,
-- chi cerca un passaggio si dichiara interessato e l'autista lo contatta.
-- Lo stato "scaduto" non è salvato: è un passaggio con data_ora passata.
CREATE TABLE passaggio (
    id_passaggio     INT AUTO_INCREMENT PRIMARY KEY,
    id_autista       INT NOT NULL,
    id_localita      INT NOT NULL,                       -- l'altra estremità (l'altra è il Campus)
    direzione        ENUM('andata','ritorno') NOT NULL,  -- andata = verso il Campus
    data_ora         DATETIME NOT NULL,                  -- partenza
    posti_liberi     TINYINT UNSIGNED NOT NULL,          -- indicati dall'autista
    note             VARCHAR(255) NULL,                  -- es. "Parto dalla stazione"
    stato            ENUM('attivo','completo','annullato') NOT NULL DEFAULT 'attivo',
    creato_il        DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT fk_pass_autista  FOREIGN KEY (id_autista)  REFERENCES utente(id_utente)     ON DELETE CASCADE,
    CONSTRAINT fk_pass_localita FOREIGN KEY (id_localita) REFERENCES localita(id_localita),
    CONSTRAINT chk_posti CHECK (posti_liberi BETWEEN 1 AND 8),
    INDEX idx_pass_ricerca (id_localita, direzione, data_ora),
    INDEX idx_pass_autista (id_autista, data_ora)
) ENGINE=InnoDB;

-- "Mi interessa": l'autista vede nome ed email istituzionale degli
-- interessati; gli altri utenti non vedono chi è interessato.
CREATE TABLE interesse_passaggio (
    id_passaggio  INT NOT NULL,
    id_utente     INT NOT NULL,
    creato_il     DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (id_passaggio, id_utente),
    CONSTRAINT fk_int_passaggio FOREIGN KEY (id_passaggio) REFERENCES passaggio(id_passaggio) ON DELETE CASCADE,
    CONSTRAINT fk_int_utente    FOREIGN KEY (id_utente)    REFERENCES utente(id_utente)       ON DELETE CASCADE
) ENGINE=InnoDB;

-- ---------------------------------------------------------------------
--  6. NOTIFICHE E PROVVEDIMENTI
-- ---------------------------------------------------------------------

-- Centro notifiche unico: avvisi, blocchi, interessi, provvedimenti.
-- id_riferimento punta all'avviso / segnalazione / passaggio / provvedimento
-- a seconda del tipo (riferimento "polimorfico", gestito in PHP).
CREATE TABLE notifica (
    id_notifica    INT AUTO_INCREMENT PRIMARY KEY,
    id_utente      INT NOT NULL,                         -- destinatario
    tipo           ENUM('avviso','blocco','interesse_passaggio','passaggio_scaduto','provvedimento') NOT NULL,
    id_riferimento INT NULL,
    testo          VARCHAR(255) NOT NULL,
    letta          BOOLEAN NOT NULL DEFAULT FALSE,
    creata_il      DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT fk_notif_utente FOREIGN KEY (id_utente) REFERENCES utente(id_utente) ON DELETE CASCADE,
    INDEX idx_notif_utente (id_utente, letta, creata_il)
) ENGINE=InnoDB;

-- Provvedimenti del gestore verso un utente: motivati e reversibili.
-- Una sospensione account va registrata qui E in utente.stato.
CREATE TABLE provvedimento (
    id_provvedimento INT AUTO_INCREMENT PRIMARY KEY,
    id_utente        INT NOT NULL,
    id_gestore       INT NOT NULL,
    tipo             ENUM('ammonimento','sospensione_account') NOT NULL,
    motivazione      VARCHAR(500) NOT NULL,              -- obbligatoria
    inizio           DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    revocato_il      DATETIME NULL,                      -- NULL = in vigore
    CONSTRAINT fk_prov_utente  FOREIGN KEY (id_utente)  REFERENCES utente(id_utente) ON DELETE CASCADE,
    CONSTRAINT fk_prov_gestore FOREIGN KEY (id_gestore) REFERENCES utente(id_utente)
) ENGINE=InnoDB;

-- ---------------------------------------------------------------------
--  7. VISTE DI SUPPORTO
-- ---------------------------------------------------------------------

-- Stato corrente di ogni zona: media PESATA delle segnalazioni degli
-- ultimi 30 minuti (peso = secondi mancanti alla scadenza, quindi le
-- segnalazioni recenti contano di più). Valori: 0 = libera, 1 = quasi
-- piena, 2 = piena. In PHP: < 0.5 libera, 0.5–1.5 quasi piena, > 1.5
-- piena, NULL = nessun dato recente, zona chiusa = "chiusa".
CREATE VIEW v_stato_zona AS
SELECT z.id_zona, z.nome, z.stato, z.capienza_indicativa,
       COUNT(a.id_aggiornamento)   AS n_segnalazioni,
       COUNT(DISTINCT a.id_utente) AS n_persone,
       MAX(a.creato_il)            AS ultima_segnalazione,
       ROUND(
         SUM((1800 - TIMESTAMPDIFF(SECOND, a.creato_il, NOW())) *
             CASE a.livello WHEN 'libera' THEN 0 WHEN 'quasi_piena' THEN 1 WHEN 'piena' THEN 2 END)
         / NULLIF(SUM(1800 - TIMESTAMPDIFF(SECOND, a.creato_il, NOW())), 0)
       , 2) AS indice_affollamento,
       (SELECT COUNT(*) FROM sosta s
         WHERE s.id_zona = z.id_zona AND s.fine IS NULL
           AND s.uscita_prevista BETWEEN NOW() AND NOW() + INTERVAL 30 MINUTE) AS auto_in_uscita
FROM zona z
LEFT JOIN aggiornamento_zona a
       ON a.id_zona = z.id_zona AND a.creato_il >= NOW() - INTERVAL 30 MINUTE
GROUP BY z.id_zona, z.nome, z.stato, z.capienza_indicativa;

-- Passaggi visibili in bacheca: attivi e con partenza futura.
CREATE VIEW v_passaggi_bacheca AS
SELECT p.id_passaggio, p.id_autista, u.nome AS nome_autista,
       p.id_localita, l.nome AS localita, p.direzione, p.data_ora,
       p.posti_liberi, p.note,
       (SELECT COUNT(*) FROM interesse_passaggio i WHERE i.id_passaggio = p.id_passaggio) AS n_interessati
FROM passaggio p
JOIN localita l ON l.id_localita = p.id_localita
JOIN utente   u ON u.id_utente   = p.id_autista
WHERE p.stato = 'attivo' AND p.data_ora > NOW();

-- Coda delle segnalazioni di blocco per l'area gestore, con lo storico
-- del proprietario (ricevute negli ultimi 30 giorni) e del segnalante.
CREATE VIEW v_segnalazioni_gestore AS
SELECT sb.id_segnalazione, sb.creata_il, sb.targa_segnalata,
       sb.id_veicolo IS NOT NULL AS targa_registrata,
       sb.stato, sb.id_zona,
       sb.id_segnalante, CONCAT(us.nome, ' ', us.cognome) AS segnalante,
       v.id_utente AS id_proprietario,
       CONCAT(up.nome, ' ', up.cognome) AS proprietario,     -- visibile solo al gestore
       (SELECT COUNT(*) FROM segnalazione_blocco x
          JOIN veicolo vx ON vx.id_veicolo = x.id_veicolo
         WHERE vx.id_utente = v.id_utente
           AND x.creata_il >= NOW() - INTERVAL 30 DAY) AS ricevute_30gg,
       (SELECT COUNT(*) FROM segnalazione_blocco y WHERE y.id_segnalante = sb.id_segnalante) AS inviate_segnalante,
       (SELECT COUNT(*) FROM segnalazione_blocco y WHERE y.id_segnalante = sb.id_segnalante AND y.stato = 'falsa') AS false_segnalante
FROM segnalazione_blocco sb
JOIN utente us      ON us.id_utente = sb.id_segnalante
LEFT JOIN veicolo v ON v.id_veicolo = sb.id_veicolo
LEFT JOIN utente up ON up.id_utente = v.id_utente;

-- Affollamento per giorno della settimana e fascia oraria (statistiche gestore).
CREATE VIEW v_affollamento_fasce AS
SELECT DAYOFWEEK(creato_il) AS giorno_settimana,   -- 1 = domenica
       HOUR(creato_il)      AS ora,
       id_zona,
       COUNT(*)             AS n_segnalazioni,
       ROUND(SUM(livello = 'piena') / COUNT(*), 2) AS quota_piena
FROM aggiornamento_zona
GROUP BY DAYOFWEEK(creato_il), HOUR(creato_il), id_zona;

-- ---------------------------------------------------------------------
--  8. PROCEDURA PER RIGENERARE I DATI "IN TEMPO REALE"
-- ---------------------------------------------------------------------
-- Segnalazioni e soste di esempio sono relative a NOW() e dopo 30 minuti
-- risultano scadute. Prima della demo eseguire:   CALL rigenera_demo();

DELIMITER //
CREATE PROCEDURE rigenera_demo()
BEGIN
    DELETE FROM aggiornamento_zona WHERE creato_il >= NOW() - INTERVAL 1 DAY;
    DELETE FROM sosta;

    INSERT INTO aggiornamento_zona (id_zona, id_utente, livello, creato_il) VALUES
     (1, 1, 'quasi_piena', NOW() - INTERVAL 12 MINUTE),
     (1, 2, 'quasi_piena', NOW() - INTERVAL 5 MINUTE),
     (1, 5, 'piena',       NOW() - INTERVAL 20 MINUTE),
     (2, 5, 'quasi_piena', NOW() - INTERVAL 8 MINUTE),
     (3, 1, 'piena',       NOW() - INTERVAL 2 MINUTE),
     (3, 2, 'piena',       NOW() - INTERVAL 6 MINUTE),
     (4, 1, 'libera',      NOW() - INTERVAL 12 MINUTE);

    INSERT INTO sosta (id_utente, id_zona, inizio, uscita_prevista) VALUES
     (2, 1, NOW() - INTERVAL 3 HOUR, NOW() + INTERVAL 20 MINUTE),
     (5, 1, NOW() - INTERVAL 2 HOUR, NOW() + INTERVAL 25 MINUTE),
     (1, 3, NOW() - INTERVAL 1 HOUR, NOW() + INTERVAL 4 HOUR);
END //
DELIMITER ;

-- =====================================================================
--  DATI DI ESEMPIO (basati sulle personas)
--  Password di tutti gli utenti: "password"
-- =====================================================================

INSERT INTO localita (nome, provincia) VALUES
 ('Cesena','FC'), ('Forlì','FC'), ('Faenza','RA'), ('Rimini','RN'), ('Ravenna','RA');

INSERT INTO utente (nome, cognome, email, password_hash, ruolo, corso_studio, id_localita) VALUES
 ('Giacomo','Rossi','giacomo.rossi@studio.unibo.it','$2y$10$92IXUNpkjO0rOQ5byMi.Ye4oKoEa3Ro9llC/.og/at2.uheWG/igi','studente','Ingegneria e Scienze Informatiche',1),
 ('Giulio','Bianchi','giulio.bianchi@studio.unibo.it','$2y$10$92IXUNpkjO0rOQ5byMi.Ye4oKoEa3Ro9llC/.og/at2.uheWG/igi','studente','Ingegneria Biomedica',2),
 ('Elisa','Verdi','elisa.verdi@studio.unibo.it','$2y$10$92IXUNpkjO0rOQ5byMi.Ye4oKoEa3Ro9llC/.og/at2.uheWG/igi','studente','Psicologia',3),
 ('Alessandro','Neri','alessandro.neri@unibo.it','$2y$10$92IXUNpkjO0rOQ5byMi.Ye4oKoEa3Ro9llC/.og/at2.uheWG/igi','gestore',NULL,1),
 ('Marco','Gialli','marco.gialli@studio.unibo.it','$2y$10$92IXUNpkjO0rOQ5byMi.Ye4oKoEa3Ro9llC/.og/at2.uheWG/igi','studente','Architettura',3),
 ('Paolo','Riva','paolo.riva@studio.unibo.it','$2y$10$92IXUNpkjO0rOQ5byMi.Ye4oKoEa3Ro9llC/.og/at2.uheWG/igi','studente','Ingegneria e Scienze Informatiche',4);

INSERT INTO veicolo (id_utente, targa) VALUES
 (1,'GA123BC'),
 (2,'GB456DE'),
 (5,'GC789FG'),
 (6,'LM789NO');

INSERT INTO zona (nome, descrizione, capienza_indicativa) VALUES
 ('Zona 1','Ingresso nord, vicino alle aule',120),
 ('Zona 2','Lato biblioteca',80),
 ('Zona 3','Lato mensa',100),
 ('Zona 4','Parcheggio sud, più distante',150);

CALL rigenera_demo();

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

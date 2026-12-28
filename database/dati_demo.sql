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
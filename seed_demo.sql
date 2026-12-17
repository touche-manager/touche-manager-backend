-- ============================================================
-- SEED: Demo de la presentación (Touché Manager)
-- ------------------------------------------------------------
-- Tres torneos de Florete Senior Masculino, organizados por organizador.demo@touche.com:
--   5200 Copa Touché Demo       → INSCRIPCIÓN: 10 pagos + 2 pendientes, árbitro 3 con solicitud
--                                  pendiente. Para sortear poules y arbitrar en vivo.
--   5201 Torneo Apertura        → POULES: la poule 1 terminó y a la poule 2 le falta un asalto.
--                                  Para cerrar la fase, generar el bracket y jugar semis y final.
--   5202 Nacional de Otoño      → FINALIZADO hace 2 semanas: resultados, bracket y rankings.
--
-- Usuarios (contraseña: password123):
--   organizador.demo@touche.com
--   arbitro.demo1@touche.com, arbitro.demo2@touche.com, arbitro.demo3@touche.com
--   atleta.demo@touche.com (Nicolás Ferreyra, 1.º en la siembra del Apertura) y 13 tiradores más
--
-- Las poules, los asaltos y el bracket se generaron jugando los torneos con la API real
-- (el registro de toques se reconstruye del resultado de cada asalto; generado el 2026-12-17 03:47:12 UTC), así que respetan exactamente la lógica del backend.
--
-- Se puede volver a correr antes de la presentación: borra todo lo que pasó en estos tres
-- torneos (poules, asaltos, inscripciones, notificaciones) y los deja como al principio.
-- Las cuentas y los tokens de notificaciones push de los usuarios demo se conservan.
-- Todos los ids van desde 5000 para no chocar con los otros seeds.
-- ============================================================

BEGIN;
SET client_encoding TO 'UTF8';

-- 1. RESET de los torneos demo
DELETE FROM bout_events   WHERE bout_id IN (SELECT id FROM bouts WHERE tournament_id IN (5200, 5201, 5202));
DELETE FROM notifications WHERE tournament_id IN (5200, 5201, 5202)
                             OR bout_id IN (SELECT id FROM bouts WHERE tournament_id IN (5200, 5201, 5202))
                             OR recipient_user_id BETWEEN 5000 AND 5023;
DELETE FROM bout_referees  WHERE bout_id IN (SELECT id FROM bouts WHERE tournament_id IN (5200, 5201, 5202));
DELETE FROM bouts          WHERE tournament_id IN (5200, 5201, 5202);
DELETE FROM poule_referees WHERE poule_id IN (SELECT id FROM poules WHERE tournament_id IN (5200, 5201, 5202));
DELETE FROM poule_athletes WHERE poule_id IN (SELECT id FROM poules WHERE tournament_id IN (5200, 5201, 5202));
DELETE FROM poules         WHERE tournament_id IN (5200, 5201, 5202);
DELETE FROM enrollments    WHERE tournament_id IN (5200, 5201, 5202);
DELETE FROM referee_applications WHERE tournament_id IN (5200, 5201, 5202);
DELETE FROM tournaments    WHERE id IN (5200, 5201, 5202);

-- 2. PERSONAS, TORNEOS, INSCRIPCIONES Y SOLICITUDES DE ÁRBITROS
INSERT INTO roles (name) VALUES ('ATHLETE')   ON CONFLICT (name) DO NOTHING;
INSERT INTO roles (name) VALUES ('REFEREE')   ON CONFLICT (name) DO NOTHING;
INSERT INTO roles (name) VALUES ('ORGANIZER') ON CONFLICT (name) DO NOTHING;

-- password = "password123" for every demo user
INSERT INTO users (id, email, password, active, created_at) VALUES
  (5000, 'organizador.demo@touche.com', '$2a$10$D/jfkyiLy3zvhG6tYWRAlerCA1he4/2sMvj00p7NjvjyXy.xKmGU2', true, NOW()),
  (5001, 'arbitro.demo1@touche.com',    '$2a$10$D/jfkyiLy3zvhG6tYWRAlerCA1he4/2sMvj00p7NjvjyXy.xKmGU2', true, NOW()),
  (5002, 'arbitro.demo2@touche.com',    '$2a$10$D/jfkyiLy3zvhG6tYWRAlerCA1he4/2sMvj00p7NjvjyXy.xKmGU2', true, NOW()),
  (5003, 'arbitro.demo3@touche.com',    '$2a$10$D/jfkyiLy3zvhG6tYWRAlerCA1he4/2sMvj00p7NjvjyXy.xKmGU2', true, NOW()),
  (5010, 'atleta.demo@touche.com',      '$2a$10$D/jfkyiLy3zvhG6tYWRAlerCA1he4/2sMvj00p7NjvjyXy.xKmGU2', true, NOW()),
  (5011, 'gaston.villalba@touche.com',  '$2a$10$D/jfkyiLy3zvhG6tYWRAlerCA1he4/2sMvj00p7NjvjyXy.xKmGU2', true, NOW()),
  (5012, 'ignacio.ledesma@touche.com',  '$2a$10$D/jfkyiLy3zvhG6tYWRAlerCA1he4/2sMvj00p7NjvjyXy.xKmGU2', true, NOW()),
  (5013, 'facundo.quiroga@touche.com',  '$2a$10$D/jfkyiLy3zvhG6tYWRAlerCA1he4/2sMvj00p7NjvjyXy.xKmGU2', true, NOW()),
  (5014, 'agustin.paz@touche.com',      '$2a$10$D/jfkyiLy3zvhG6tYWRAlerCA1he4/2sMvj00p7NjvjyXy.xKmGU2', true, NOW()),
  (5015, 'emiliano.rios@touche.com',    '$2a$10$D/jfkyiLy3zvhG6tYWRAlerCA1he4/2sMvj00p7NjvjyXy.xKmGU2', true, NOW()),
  (5016, 'leandro.ojeda@touche.com',    '$2a$10$D/jfkyiLy3zvhG6tYWRAlerCA1he4/2sMvj00p7NjvjyXy.xKmGU2', true, NOW()),
  (5017, 'franco.medina@touche.com',    '$2a$10$D/jfkyiLy3zvhG6tYWRAlerCA1he4/2sMvj00p7NjvjyXy.xKmGU2', true, NOW()),
  (5018, 'diego.sosa@touche.com',       '$2a$10$D/jfkyiLy3zvhG6tYWRAlerCA1he4/2sMvj00p7NjvjyXy.xKmGU2', true, NOW()),
  (5019, 'matias.correa@touche.com',    '$2a$10$D/jfkyiLy3zvhG6tYWRAlerCA1he4/2sMvj00p7NjvjyXy.xKmGU2', true, NOW()),
  (5020, 'pablo.herrera@touche.com',    '$2a$10$D/jfkyiLy3zvhG6tYWRAlerCA1he4/2sMvj00p7NjvjyXy.xKmGU2', true, NOW()),
  (5021, 'cristian.molina@touche.com',  '$2a$10$D/jfkyiLy3zvhG6tYWRAlerCA1he4/2sMvj00p7NjvjyXy.xKmGU2', true, NOW()),
  (5022, 'hernan.vega@touche.com',      '$2a$10$D/jfkyiLy3zvhG6tYWRAlerCA1he4/2sMvj00p7NjvjyXy.xKmGU2', true, NOW()),
  (5023, 'sergio.navarro@touche.com',   '$2a$10$D/jfkyiLy3zvhG6tYWRAlerCA1he4/2sMvj00p7NjvjyXy.xKmGU2', true, NOW())
ON CONFLICT (id) DO NOTHING;

INSERT INTO user_roles (user_id, role_id) SELECT 5000, id FROM roles WHERE name = 'ORGANIZER' ON CONFLICT DO NOTHING;
INSERT INTO user_roles (user_id, role_id) SELECT u.id, r.id FROM users u, roles r WHERE u.id BETWEEN 5001 AND 5003 AND r.name = 'REFEREE' ON CONFLICT DO NOTHING;
INSERT INTO user_roles (user_id, role_id) SELECT u.id, r.id FROM users u, roles r WHERE u.id BETWEEN 5010 AND 5023 AND r.name = 'ATHLETE' ON CONFLICT DO NOTHING;

INSERT INTO athletes (id, user_id, first_name, last_name, dni, birth_date, gender, dominant_hand, club, province) VALUES
  (5110, 5010, 'Nicolás',   'Ferreyra',  '38500110', '1996-03-14', 'MALE', 'RIGHT', 'Club Universitario de Córdoba', 'Córdoba'),
  (5111, 5011, 'Gastón',    'Villalba',  '38500111', '1995-07-02', 'MALE', 'LEFT',  'Gimnasia y Esgrima de Rosario', 'Santa Fe'),
  (5112, 5012, 'Ignacio',   'Ledesma',   '38500112', '1998-11-21', 'MALE', 'RIGHT', 'Club de Esgrima Buenos Aires',  'Buenos Aires'),
  (5113, 5013, 'Facundo',   'Quiroga',   '38500113', '1999-01-30', 'MALE', 'RIGHT', 'Círculo de Esgrima Mendoza',    'Mendoza'),
  (5114, 5014, 'Agustín',   'Paz',       '38500114', '1997-05-09', 'MALE', 'LEFT',  'Club Comunicaciones',           'Buenos Aires'),
  (5115, 5015, 'Emiliano',  'Ríos',      '38500115', '2000-08-17', 'MALE', 'RIGHT', 'Club Universitario de Córdoba', 'Córdoba'),
  (5116, 5016, 'Leandro',   'Ojeda',     '38500116', '1994-12-03', 'MALE', 'RIGHT', 'Club Atlético Tucumán',         'Tucumán'),
  (5117, 5017, 'Franco',    'Medina',    '38500117', '2001-02-25', 'MALE', 'RIGHT', 'Gimnasia y Esgrima de Rosario', 'Santa Fe'),
  (5118, 5018, 'Diego',     'Sosa',      '38500118', '1993-06-11', 'MALE', 'LEFT',  'Club de Esgrima La Plata',      'Buenos Aires'),
  (5119, 5019, 'Matías',    'Correa',    '38500119', '1998-09-28', 'MALE', 'RIGHT', 'Círculo de Esgrima Mendoza',    'Mendoza'),
  (5120, 5020, 'Pablo',     'Herrera',   '38500120', '1996-10-05', 'MALE', 'RIGHT', 'Club Comunicaciones',           'Buenos Aires'),
  (5121, 5021, 'Cristian',  'Molina',    '38500121', '1999-04-19', 'MALE', 'LEFT',  'Club Atlético Tucumán',         'Tucumán'),
  (5122, 5022, 'Hernán',    'Vega',      '38500122', '1997-01-08', 'MALE', 'RIGHT', 'Club de Esgrima La Plata',      'Buenos Aires'),
  (5123, 5023, 'Sergio',    'Navarro',   '38500123', '1995-03-27', 'MALE', 'RIGHT', 'Club de Esgrima Buenos Aires',  'Buenos Aires')
ON CONFLICT (id) DO NOTHING;

-- 5200: open for enrollment, ready to draw poules live during the demo
-- 5201: poules almost done (one bout left), ready to finish and generate the bracket
-- 5202: finished two weeks ago, for results and rankings
INSERT INTO tournaments (id, name, weapon, category, gender, location, date, base_price, created_by_user_id, phase, advancement_rate, is_national) VALUES
  (5200, 'Copa Touché Demo — Florete Senior Masculino', 'FOIL', 'SENIOR', 'MALE', 'Club Universitario de Córdoba', CURRENT_DATE + 10, 9000.00, 5000, 'ENROLLMENT', 1.00, false),
  (5201, 'Torneo Apertura — Florete Senior Masculino',  'FOIL', 'SENIOR', 'MALE', 'Gimnasia y Esgrima de Rosario', CURRENT_DATE,      9000.00, 5000, 'ENROLLMENT', 0.33, false),
  (5202, 'Nacional de Otoño — Florete Senior Masculino','FOIL', 'SENIOR', 'MALE', 'Club de Esgrima Buenos Aires',  CURRENT_DATE - 14, 12000.00, 5000, 'ENROLLMENT', 1.00, true)
ON CONFLICT (id) DO NOTHING;

INSERT INTO enrollments (id, athlete_id, tournament_id, enrollment_date, amount, status, payment_id)
SELECT 5300 + (t.id - 5200) * 20 + (a.id - 5110), a.id, t.id, NOW() - INTERVAL '3 days',
       t.base_price,
       CASE WHEN t.id = 5200 AND a.id >= 5120 THEN 'PENDING_PAYMENT' ELSE 'PAID' END,
       CASE WHEN t.id = 5200 AND a.id >= 5120 THEN NULL ELSE 'demo-' || t.id || '-' || a.id END
FROM tournaments t
JOIN athletes a ON (t.id = 5200 AND a.id BETWEEN 5110 AND 5121)
                OR (t.id = 5201 AND a.id BETWEEN 5110 AND 5121)
                OR (t.id = 5202 AND a.id IN (5110, 5111, 5112, 5113, 5116, 5118, 5122, 5123))
ON CONFLICT (athlete_id, tournament_id) DO NOTHING;

INSERT INTO referee_applications (id, tournament_id, referee_id, status, applied_at, reviewed_at) VALUES
  (5400, 5200, 5001, 'ACCEPTED', NOW() - INTERVAL '5 days', NOW() - INTERVAL '4 days'),
  (5401, 5200, 5002, 'ACCEPTED', NOW() - INTERVAL '5 days', NOW() - INTERVAL '4 days'),
  (5402, 5200, 5003, 'PENDING',  NOW() - INTERVAL '1 day',  NULL),
  (5403, 5201, 5001, 'ACCEPTED', NOW() - INTERVAL '5 days', NOW() - INTERVAL '4 days'),
  (5404, 5201, 5002, 'ACCEPTED', NOW() - INTERVAL '5 days', NOW() - INTERVAL '4 days'),
  (5405, 5202, 5001, 'ACCEPTED', NOW() - INTERVAL '20 days', NOW() - INTERVAL '19 days'),
  (5406, 5202, 5002, 'ACCEPTED', NOW() - INTERVAL '20 days', NOW() - INTERVAL '19 days')
ON CONFLICT DO NOTHING;

-- 3. POULES, ASALTOS, EVENTOS Y BRACKET (generados con la API)
INSERT INTO poules (id, number, status, tournament_id) VALUES
  (6000, 1, 'FINISHED', 5202),
  (6001, 2, 'FINISHED', 5202),
  (6002, 1, 'FINISHED', 5201),
  (6003, 2, 'IN_PROGRESS', 5201)
ON CONFLICT DO NOTHING;
INSERT INTO poule_athletes (poule_id, athlete_id) VALUES
  (6000, 5122),
  (6000, 5118),
  (6000, 5113),
  (6000, 5110),
  (6001, 5123),
  (6001, 5112),
  (6001, 5116),
  (6001, 5111),
  (6002, 5111),
  (6002, 5114),
  (6002, 5116),
  (6002, 5118),
  (6002, 5113),
  (6002, 5120),
  (6003, 5119),
  (6003, 5121),
  (6003, 5110),
  (6003, 5115),
  (6003, 5117),
  (6003, 5112)
ON CONFLICT DO NOTHING;
INSERT INTO poule_referees (poule_id, user_id) VALUES
  (6000, 5001),
  (6001, 5002),
  (6002, 5001),
  (6003, 5002)
ON CONFLICT DO NOTHING;
INSERT INTO bouts (id, bout_order, bracket_position, current_period, elapsed_seconds, elimination_round, finished_at, format, piste, priority, score_left, score_right, started_at, status, timer_paused, athlete_left_id, athlete_right_id, poule_id, tournament_id, winner_id) VALUES
  (6010, 5, NULL, 1, 145, NULL, '2026-12-17 03:45:13.1994', 'POULE', 'Pista 2', NULL, 5, 1, '2026-12-17 03:45:12.866538', 'FINISHED', true, 5111, 5123, 6001, 5202, 5111),
  (6030, 12, NULL, 1, 91, NULL, '2026-12-17 03:45:24.370377', 'POULE', 'Pista 1', NULL, 5, 4, '2026-12-17 03:45:24.06933', 'FINISHED', true, 5116, 5120, 6002, 5201, 5116),
  (6024, 6, NULL, 1, 154, NULL, '2026-12-17 03:45:22.542833', 'POULE', 'Pista 1', NULL, 5, 1, '2026-12-17 03:45:22.330204', 'FINISHED', true, 5120, 5118, 6002, 5201, 5120),
  (6033, 15, NULL, 1, 89, NULL, '2026-12-17 03:45:25.041063', 'POULE', 'Pista 1', NULL, 2, 5, '2026-12-17 03:45:24.831087', 'FINISHED', true, 5120, 5114, 6002, 5201, 5114),
  (6022, 4, NULL, 1, 161, NULL, '2026-12-17 03:45:22.057705', 'POULE', 'Pista 1', NULL, 4, 5, '2026-12-17 03:45:21.784218', 'FINISHED', true, 5113, 5120, 6002, 5201, 5120),
  (6027, 9, NULL, 1, 133, NULL, '2026-12-17 03:45:23.384346', 'POULE', 'Pista 1', NULL, 3, 5, '2026-12-17 03:45:23.143544', 'FINISHED', true, 5113, 5116, 6002, 5201, 5116),
  (6036, 3, NULL, 1, 162, NULL, '2026-12-17 03:45:25.889939', 'POULE', 'Pista 2', NULL, 0, 5, '2026-12-17 03:45:25.653145', 'FINISHED', true, 5121, 5110, 6003, 5201, 5110),
  (6026, 8, NULL, 1, 135, NULL, '2026-12-17 03:45:23.119436', 'POULE', 'Pista 1', NULL, 5, 3, '2026-12-17 03:45:22.888827', 'FINISHED', true, 5111, 5118, 6002, 5201, 5111),
  (6037, 4, NULL, 1, 165, NULL, '2026-12-17 03:45:26.17261', 'POULE', 'Pista 2', NULL, 5, 4, '2026-12-17 03:45:25.913751', 'FINISHED', true, 5117, 5112, 6003, 5201, 5117),
  (6028, 10, NULL, 1, 156, NULL, '2026-12-17 03:45:23.584713', 'POULE', 'Pista 1', NULL, 5, 0, '2026-12-17 03:45:23.405944', 'FINISHED', true, 5111, 5120, 6002, 5201, 5111),
  (6013, NULL, 2, 1, 180, 'QUARTERFINAL', '2026-12-17 03:45:15.6411', 'ELIMINATION', 'Pista 2', NULL, 12, 15, '2026-12-17 03:45:14.871917', 'FINISHED', true, 5112, 5118, NULL, 5202, 5118),
  (6011, 6, NULL, 1, 162, NULL, '2026-12-17 03:45:13.587253', 'POULE', 'Pista 2', NULL, 5, 3, '2026-12-17 03:45:13.242669', 'FINISHED', true, 5112, 5116, 6001, 5202, 5112),
  (6007, 2, NULL, 1, 128, NULL, '2026-12-17 03:45:12.167524', 'POULE', 'Pista 2', NULL, 4, 5, '2026-12-17 03:45:11.650735', 'FINISHED', true, 5116, 5111, 6001, 5202, 5111),
  (6012, NULL, 1, 1, 100, 'QUARTERFINAL', '2026-12-17 03:45:14.742729', 'ELIMINATION', 'Pista Central', NULL, 14, 15, '2026-12-17 03:45:13.80466', 'FINISHED', true, 5122, 5113, NULL, 5202, 5113),
  (6003, 4, NULL, 1, 128, NULL, '2026-12-17 03:45:10.4703', 'POULE', 'Pista 1', NULL, 4, 5, '2026-12-17 03:45:09.955413', 'FINISHED', true, 5118, 5110, 6000, 5202, 5110),
  (6040, 7, NULL, 1, 110, NULL, '2026-12-17 03:45:26.921749', 'POULE', 'Pista 2', NULL, 5, 2, '2026-12-17 03:45:26.631968', 'FINISHED', true, 5121, 5117, 6003, 5201, 5121),
  (6000, 1, NULL, 1, 74, NULL, '2026-12-17 03:45:08.521207', 'POULE', 'Pista 1', NULL, 2, 5, '2026-12-17 03:45:07.772334', 'FINISHED', true, 5122, 5118, 6000, 5202, 5118),
  (6014, NULL, 3, 1, 180, 'QUARTERFINAL', '2026-12-17 03:45:16.465752', 'ELIMINATION', 'Pista Central', NULL, 15, 13, '2026-12-17 03:45:15.727546', 'FINISHED', true, 5110, 5123, NULL, 5202, 5110),
  (6015, NULL, 4, 1, 152, 'QUARTERFINAL', '2026-12-17 03:45:17.3174', 'ELIMINATION', 'Pista 2', NULL, 15, 12, '2026-12-17 03:45:16.54625', 'FINISHED', true, 5111, 5116, NULL, 5202, 5111),
  (6017, NULL, 2, 1, 81, 'SEMIFINAL', '2026-12-17 03:45:18.93307', 'ELIMINATION', 'Pista 2', NULL, 15, 9, '2026-12-17 03:45:18.307477', 'FINISHED', true, 5110, 5111, NULL, 5202, 5110),
  (6016, NULL, 1, 1, 173, 'SEMIFINAL', '2026-12-17 03:45:18.204878', 'ELIMINATION', 'Pista Central', NULL, 15, 14, '2026-12-17 03:45:17.45912', 'FINISHED', true, 5113, 5118, NULL, 5202, 5113),
  (6008, 3, NULL, 1, 70, NULL, '2026-12-17 03:45:12.535155', 'POULE', 'Pista 2', NULL, 2, 5, '2026-12-17 03:45:12.199681', 'FINISHED', true, 5123, 5116, 6001, 5202, 5116),
  (6029, 11, NULL, 1, 111, NULL, '2026-12-17 03:45:24.041133', 'POULE', 'Pista 1', NULL, 4, 5, '2026-12-17 03:45:23.612929', 'FINISHED', true, 5118, 5114, 6002, 5201, 5114),
  (6004, 5, NULL, 1, 151, NULL, '2026-12-17 03:45:10.826147', 'POULE', 'Pista 1', NULL, 2, 5, '2026-12-17 03:45:10.518042', 'FINISHED', true, 5110, 5122, 6000, 5202, 5122),
  (6001, 2, NULL, 1, 155, NULL, '2026-12-17 03:45:09.073921', 'POULE', 'Pista 1', NULL, 2, 5, '2026-12-17 03:45:08.583969', 'FINISHED', true, 5113, 5110, 6000, 5202, 5110),
  (6031, 13, NULL, 1, 150, NULL, '2026-12-17 03:45:24.597143', 'POULE', 'Pista 1', NULL, 2, 5, '2026-12-17 03:45:24.393386', 'FINISHED', true, 5113, 5111, 6002, 5201, 5111),
  (6042, 9, NULL, 1, 103, NULL, '2026-12-17 03:45:27.867626', 'POULE', 'Pista 2', NULL, 2, 5, '2026-12-17 03:45:27.580537', 'FINISHED', true, 5117, 5110, 6003, 5201, 5110),
  (6032, 14, NULL, 1, 93, NULL, '2026-12-17 03:45:24.80443', 'POULE', 'Pista 1', NULL, 1, 5, '2026-12-17 03:45:24.625685', 'FINISHED', true, 5116, 5118, 6002, 5201, 5118),
  (6018, NULL, 1, 1, 78, 'FINAL', '2026-12-17 03:45:19.868403', 'ELIMINATION', 'Pista Central', NULL, 14, 15, '2026-12-17 03:45:19.086339', 'FINISHED', true, 5113, 5110, NULL, 5202, 5110),
  (6009, 4, NULL, 1, 100, NULL, '2026-12-17 03:45:12.832837', 'POULE', 'Pista 2', NULL, 5, 1, '2026-12-17 03:45:12.574151', 'FINISHED', true, 5112, 5111, 6001, 5202, 5112),
  (6002, 3, NULL, 1, 144, NULL, '2026-12-17 03:45:09.896106', 'POULE', 'Pista 1', NULL, 5, 3, '2026-12-17 03:45:09.152703', 'FINISHED', true, 5122, 5113, 6000, 5202, 5122),
  (6005, 6, NULL, 1, 151, NULL, '2026-12-17 03:45:11.211995', 'POULE', 'Pista 1', NULL, 3, 5, '2026-12-17 03:45:10.861792', 'FINISHED', true, 5118, 5113, 6000, 5202, 5113),
  (6006, 1, NULL, 1, 145, NULL, '2026-12-17 03:45:11.590712', 'POULE', 'Pista 2', NULL, 5, 0, '2026-12-17 03:45:11.327068', 'FINISHED', true, 5123, 5112, 6001, 5202, 5123),
  (6034, 1, NULL, 1, 156, NULL, '2026-12-17 03:45:25.316344', 'POULE', 'Pista 2', NULL, 5, 0, '2026-12-17 03:45:25.125446', 'FINISHED', true, 5119, 5121, 6003, 5201, 5119),
  (6035, 2, NULL, 1, 112, NULL, '2026-12-17 03:45:25.617807', 'POULE', 'Pista 2', NULL, 1, 5, '2026-12-17 03:45:25.345963', 'FINISHED', true, 5115, 5117, 6003, 5201, 5117),
  (6038, 5, NULL, 1, 152, NULL, '2026-12-17 03:45:26.407171', 'POULE', 'Pista 2', NULL, 5, 2, '2026-12-17 03:45:26.192064', 'FINISHED', true, 5110, 5119, 6003, 5201, 5110),
  (6041, 8, NULL, 1, 174, NULL, '2026-12-17 03:45:27.54967', 'POULE', 'Pista 2', NULL, 5, 2, '2026-12-17 03:45:27.046405', 'FINISHED', true, 5119, 5115, 6003, 5201, 5119),
  (6039, 6, NULL, 1, 147, NULL, '2026-12-17 03:45:26.606192', 'POULE', 'Pista 2', NULL, 0, 5, '2026-12-17 03:45:26.428411', 'FINISHED', true, 5112, 5115, 6003, 5201, 5115),
  (6019, 1, NULL, 1, 75, NULL, '2026-12-17 03:45:21.205134', 'POULE', 'Pista 1', NULL, 2, 5, '2026-12-17 03:45:20.964352', 'FINISHED', true, 5111, 5114, 6002, 5201, 5114),
  (6020, 2, NULL, 1, 172, NULL, '2026-12-17 03:45:21.451773', 'POULE', 'Pista 1', NULL, 5, 2, '2026-12-17 03:45:21.230839', 'FINISHED', true, 5118, 5113, 6002, 5201, 5118),
  (6023, 5, NULL, 1, 156, NULL, '2026-12-17 03:45:22.303101', 'POULE', 'Pista 1', NULL, 2, 5, '2026-12-17 03:45:22.082417', 'FINISHED', true, 5116, 5111, 6002, 5201, 5111),
  (6021, 3, NULL, 1, 106, NULL, '2026-12-17 03:45:21.756727', 'POULE', 'Pista 1', NULL, 5, 3, '2026-12-17 03:45:21.479384', 'FINISHED', true, 5114, 5116, 6002, 5201, 5114),
  (6025, 7, NULL, 1, 146, NULL, '2026-12-17 03:45:22.8624', 'POULE', 'Pista 1', NULL, 4, 5, '2026-12-17 03:45:22.571451', 'FINISHED', true, 5114, 5113, 6002, 5201, 5113),
  (6047, 14, NULL, 1, 130, NULL, '2026-12-17 03:45:29.000173', 'POULE', 'Pista 2', NULL, 5, 1, '2026-12-17 03:45:28.856397', 'FINISHED', true, 5110, 5115, 6003, 5201, 5110),
  (6048, 15, NULL, 1, 0, NULL, NULL, 'POULE', 'Pista 2', NULL, 0, 0, NULL, 'PENDING', false, 5112, 5121, 6003, 5201, NULL),
  (6043, 10, NULL, 1, 108, NULL, '2026-12-17 03:45:28.074242', 'POULE', 'Pista 2', NULL, 5, 0, '2026-12-17 03:45:27.895657', 'FINISHED', true, 5119, 5112, 6003, 5201, 5119),
  (6044, 11, NULL, 1, 150, NULL, '2026-12-17 03:45:28.3273', 'POULE', 'Pista 2', NULL, 5, 1, '2026-12-17 03:45:28.095662', 'FINISHED', true, 5115, 5121, 6003, 5201, 5115),
  (6045, 12, NULL, 1, 151, NULL, '2026-12-17 03:45:28.55023', 'POULE', 'Pista 2', NULL, 5, 0, '2026-12-17 03:45:28.356307', 'FINISHED', true, 5110, 5112, 6003, 5201, 5110),
  (6046, 13, NULL, 1, 90, NULL, '2026-12-17 03:45:28.83721', 'POULE', 'Pista 2', NULL, 2, 5, '2026-12-17 03:45:28.5713', 'FINISHED', true, 5117, 5119, 6003, 5201, 5119)
ON CONFLICT DO NOTHING;
INSERT INTO bout_referees (bout_id, user_id) VALUES
  (6012, 5001),
  (6013, 5002),
  (6014, 5001),
  (6015, 5002),
  (6016, 5001),
  (6017, 5002),
  (6018, 5001)
ON CONFLICT DO NOTHING;
-- Touch log of every finished bout, rebuilt from its final score: the touches of both
-- fencers interleaved, the winning touch last, spread between the bout's start and finish.
-- These rows take ids from the sequence, which other seeds may have left behind their rows.
SELECT setval(pg_get_serial_sequence('bout_events', 'id'), GREATEST((SELECT COALESCE(MAX(id), 1) FROM bout_events), 1));
INSERT INTO bout_events (event_type, recorded_at, referee_email, score_delta, side, bout_id)
SELECT 'TOUCHE',
       t.started_at + (t.finished_at - t.started_at)
                      * (ROW_NUMBER() OVER (PARTITION BY t.bout_id ORDER BY t.sort_key))
                      / (t.total + 1),
       t.referee_email, 1, t.side, t.bout_id
FROM (
  SELECT b.id AS bout_id, b.started_at, b.finished_at, s.side,
         b.score_left + b.score_right AS total,
         CASE WHEN (s.side = 'LEFT'  AND b.winner_id = b.athlete_left_id  AND s.n = b.score_left)
                OR (s.side = 'RIGHT' AND b.winner_id = b.athlete_right_id AND s.n = b.score_right)
              THEN 'z' ELSE md5(b.id || s.side || s.n) END AS sort_key,
         COALESCE((SELECT u.email FROM bout_referees br JOIN users u ON u.id = br.user_id WHERE br.bout_id = b.id LIMIT 1),
                  (SELECT u.email FROM poule_referees pr JOIN users u ON u.id = pr.user_id WHERE pr.poule_id = b.poule_id LIMIT 1)) AS referee_email
  FROM bouts b
  CROSS JOIN LATERAL (
    SELECT 'LEFT' AS side, n FROM generate_series(1, b.score_left) n
    UNION ALL
    SELECT 'RIGHT', n FROM generate_series(1, b.score_right) n
  ) s
  WHERE b.tournament_id IN (5201, 5202) AND b.status = 'FINISHED'
) t;

INSERT INTO notifications (id, bout_id, created_at, message, is_read, recipient_user_id, tournament_id, type) VALUES
  (6000, NULL, '2026-12-17 03:45:06.817094', 'Fuiste asignado/a como árbitro de la Poule 1 en el torneo ''Nacional de Otoño — Florete Senior Masculino''.', true, 5001, 5202, 'REFEREE_ASSIGNMENT'),
  (6001, NULL, '2026-12-17 03:45:07.348516', 'Fuiste asignado/a como árbitro de la Poule 2 en el torneo ''Nacional de Otoño — Florete Senior Masculino''.', true, 5002, 5202, 'REFEREE_ASSIGNMENT'),
  (6026, 6012, '2026-12-17 03:45:13.737917', 'Fuiste asignado/a como árbitro para el asalto de Cuartos de final (Vega vs Quiroga) en el torneo ''Nacional de Otoño — Florete Senior Masculino''.', true, 5001, 5202, 'REFEREE_ASSIGNMENT'),
  (6027, 6013, '2026-12-17 03:45:14.811929', 'Fuiste asignado/a como árbitro para el asalto de Cuartos de final (Ledesma vs Sosa) en el torneo ''Nacional de Otoño — Florete Senior Masculino''.', true, 5002, 5202, 'REFEREE_ASSIGNMENT'),
  (6028, 6014, '2026-12-17 03:45:15.677565', 'Fuiste asignado/a como árbitro para el asalto de Cuartos de final (Ferreyra vs Navarro) en el torneo ''Nacional de Otoño — Florete Senior Masculino''.', true, 5001, 5202, 'REFEREE_ASSIGNMENT'),
  (6029, 6015, '2026-12-17 03:45:16.495093', 'Fuiste asignado/a como árbitro para el asalto de Cuartos de final (Villalba vs Ojeda) en el torneo ''Nacional de Otoño — Florete Senior Masculino''.', true, 5002, 5202, 'REFEREE_ASSIGNMENT'),
  (6030, 6016, '2026-12-17 03:45:17.402751', 'Fuiste asignado/a como árbitro para el asalto de Semifinal (Quiroga vs Sosa) en el torneo ''Nacional de Otoño — Florete Senior Masculino''.', true, 5001, 5202, 'REFEREE_ASSIGNMENT'),
  (6031, 6017, '2026-12-17 03:45:18.243454', 'Fuiste asignado/a como árbitro para el asalto de Semifinal (Ferreyra vs Villalba) en el torneo ''Nacional de Otoño — Florete Senior Masculino''.', true, 5002, 5202, 'REFEREE_ASSIGNMENT'),
  (6032, 6018, '2026-12-17 03:45:19.024008', 'Fuiste asignado/a como árbitro para el asalto de Final (Quiroga vs Ferreyra) en el torneo ''Nacional de Otoño — Florete Senior Masculino''.', true, 5001, 5202, 'REFEREE_ASSIGNMENT'),
  (6033, NULL, '2026-12-17 03:45:20.132024', 'Fuiste asignado/a como árbitro de la Poule 1 en el torneo ''Torneo Apertura — Florete Senior Masculino''.', true, 5001, 5201, 'REFEREE_ASSIGNMENT'),
  (6034, NULL, '2026-12-17 03:45:20.521346', 'Fuiste asignado/a como árbitro de la Poule 2 en el torneo ''Torneo Apertura — Florete Senior Masculino''.', true, 5002, 5201, 'REFEREE_ASSIGNMENT')
ON CONFLICT DO NOTHING;

-- Fase en la que quedó cada torneo después de jugarlo
UPDATE tournaments SET phase = 'POULES_IN_PROGRESS' WHERE id = 5201;
UPDATE tournaments SET phase = 'FINISHED' WHERE id = 5202;

-- 4. FECHAS relativas al día en que se carga el seed
DO $$
DECLARE shift interval := (now() AT TIME ZONE 'UTC') - TIMESTAMP '2026-12-17 03:47:12';
BEGIN
  UPDATE bouts SET started_at = started_at + shift, finished_at = finished_at + shift
   WHERE tournament_id IN (5201, 5202);
  UPDATE bout_events SET recorded_at = recorded_at + shift
   WHERE bout_id IN (SELECT id FROM bouts WHERE tournament_id IN (5201, 5202));
  UPDATE notifications SET created_at = created_at + shift WHERE recipient_user_id BETWEEN 5000 AND 5023;
  -- The Nacional de Otoño was played two weeks ago
  UPDATE bouts SET started_at = started_at - INTERVAL '14 days', finished_at = finished_at - INTERVAL '14 days'
   WHERE tournament_id = 5202;
  UPDATE bout_events SET recorded_at = recorded_at - INTERVAL '14 days'
   WHERE bout_id IN (SELECT id FROM bouts WHERE tournament_id = 5202);
  UPDATE notifications SET created_at = created_at - INTERVAL '14 days' WHERE tournament_id = 5202;
  UPDATE enrollments SET enrollment_date = enrollment_date - INTERVAL '20 days' WHERE tournament_id = 5202;
END $$;

-- 5. SECUENCIAS: los ids explícitos no avanzan las identity, así que se alinean con el máximo
-- para que lo que se cree desde la app no choque con filas existentes.
DO $$
DECLARE r record;
BEGIN
  FOR r IN SELECT table_name FROM information_schema.columns
            WHERE table_schema = 'public' AND column_name = 'id' AND is_identity = 'YES' LOOP
    EXECUTE format('SELECT setval(pg_get_serial_sequence(%L, ''id''), GREATEST((SELECT COALESCE(MAX(id), 1) FROM %I), 1))',
                   r.table_name, r.table_name);
  END LOOP;
END $$;

COMMIT;

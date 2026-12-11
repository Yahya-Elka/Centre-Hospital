USE centre_hospitalier;

SELECT fn_chambre_est_libre('Reanimation', 'R-05') AS R05_est_libre;   -- Doit retourner 0 (occupée par patient 4)
SELECT fn_chambre_est_libre('Cardiologie', 'B-105') AS B105_est_libre; -- Doit retourner 1 (libre)

CALL sp_admettre_hospitalisation(
    'youssef.alami@email.com',
    'mansouri@hopital.ma',
    'Cardiologie',
    'B-105'
);

SELECT * FROM v_hospitalisations_en_cours;

CALL sp_sortie_hospitalisation(
    'youssef.alami@email.com',
    NOW() + INTERVAL 3 DAY
);

SELECT fn_chambre_est_libre('Cardiologie', 'B-105') AS B105_apres_sortie;

-- CALL sp_admettre_hospitalisation('sara.bennani@email.com', 'mansouri@hopital.ma', 'Reanimation', 'R-05'); -- Chambre deja occupee
-- CALL sp_admettre_hospitalisation('nadia.idrissi@email.com', 'mansouri@hopital.ma', 'Cardiologie', 'B-200'); -- Patient deja hospitalise
-- CALL sp_sortie_hospitalisation('nadia.idrissi@email.com', '2020-01-01 10:00:00'); -- Date sortie < date entrée


-- UPDATE Hospitalisations SET date_sortie = '2020-01-01 00:00:00' WHERE id = 2;

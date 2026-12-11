USE centre_hospitalier;

-- TESTS - MODULE 3 : PLANIFICATION DES RENDEZ-VOUS

-- 1. Verifier disponibilite d'un medecin
SELECT fn_verifier_disponibilite_rdv('mansouri@hopital.ma', NOW() + INTERVAL 2 DAY) AS dispo_mansouri;
SELECT fn_verifier_disponibilite_rdv('chraibi@hopital.ma', NOW() + INTERVAL 2 DAY) AS dispo_chraibi_en_conge;

-- 2. Planifier un nouveau rendez-vous dans le futur
CALL sp_planifier_rendez_vous(
    'mansouri@hopital.ma',
    'youssef.alami@email.com',
    NOW() + INTERVAL 3 DAY,
    'Suivi cardiologie'
);

-- 3. Cloturer ou annuler un rendez-vous (id = 3 est Planifie)
CALL sp_cloturer_ou_annuler_rdv(3, 'Annulé');

-- 4. Tests des cas d'erreur (decommente une ligne a la fois) :
-- CALL sp_planifier_rendez_vous('mansouri@hopital.ma', 'youssef.alami@email.com', '2020-01-01 10:00:00', 'Passe');
-- CALL sp_planifier_rendez_vous('chraibi@hopital.ma', 'youssef.alami@email.com', NOW() + INTERVAL 4 DAY, 'Medecin en conge');
-- CALL sp_cloturer_ou_annuler_rdv(1, 'Annulé'); -- Deja Termine

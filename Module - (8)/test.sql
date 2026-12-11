USE centre_hospitalier;

-- TESTS - MODULE 8 

-- 1. Affecter un employe actif a un shift
CALL sp_affecter_planning('s.ouazzani@hopital.ma', CURDATE(), 'Matin');
CALL sp_affecter_planning('m.fassi@hopital.ma', CURDATE(), 'Après-midi');

-- 2. Pointer la presence (1 = present, 0 = absent)
CALL sp_pointer_presence(1, TRUE);
CALL sp_pointer_presence(3, FALSE);

-- 3. Bilan des absences d'un service pour decembre 2026
CALL sp_bilan_absences_service('Urgences', 12, 2026);
CALL sp_bilan_absences_service('Accueil', 12, 2026);

-- 4. Voir le planning du jour via la vue
SELECT * FROM v_planning_jour;

-- 5. Generer un planning sur 3 jours avec la boucle WHILE
CALL sp_generer_planning_semaine('h.benjelloun@hopital.ma', '2026-12-15', 3, 'Matin');

-- 6. Tests des cas d'erreur (decommente une ligne a la fois) :
-- CALL sp_affecter_planning('r.kettani@hopital.ma', CURDATE(), 'Matin');       -- Employe inactif
-- CALL sp_affecter_planning('s.ouazzani@hopital.ma', CURDATE(), 'Matin');      -- Deja affecte a ce shift
-- CALL sp_affecter_planning('s.ouazzani@hopital.ma', CURDATE(), 'Soir');       -- Shift invalide
-- CALL sp_pointer_presence(999, TRUE);                                         -- Planning inexistant
-- CALL sp_bilan_absences_service('Urgences', 15, 2026);                        -- Mois invalide

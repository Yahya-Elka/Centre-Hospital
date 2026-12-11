USE centre_hospitalier;

-- TESTS - MODULE 2 : GESTION DES MEDECINS & DISPONIBILITES

-- 1. Changer le statut d'un medecin
CALL sp_changer_statut_medecin('mansouri@hopital.ma', 'En consultation', @res);
SELECT @res AS resultat_statut;

CALL sp_changer_statut_medecin('mansouri@hopital.ma', 'Disponible', @res);
SELECT @res AS resultat_statut;

-- 2. Tester des cas d'erreur de statut
CALL sp_changer_statut_medecin('inconnu@hopital.ma', 'Disponible', @res);
SELECT @res AS resultat_inconnu;

CALL sp_changer_statut_medecin('mansouri@hopital.ma', 'StatutInvalide', @res);
SELECT @res AS resultat_invalide;

-- 3. Rechercher les medecins disponibles par specialite
CALL sp_rechercher_medecins_disponibles('Cardiologie', @res);
SELECT @res AS resultat_recherche;

CALL sp_rechercher_medecins_disponibles('Chirurgie', @res);
SELECT @res AS resultat_aucun_dispo;

-- ==== RDV Traitement =====
-- Traitement rdv
drop procedure if exists CloturerRDV_Et_Traitement;

delimiter \\

create procedure CloturerRDV_Et_Traitement(p_email_pation);

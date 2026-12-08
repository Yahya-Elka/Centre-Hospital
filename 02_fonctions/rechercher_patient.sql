-- rechecher patient
drop function if exists rechercher_patient;

delimiter //

create function rechercher_patient(p_email_patient varchar(50))
returns int
reads sql data
begin
    declare v_id int;

    select id into v_id
    from Patients
    where email = p_email_patient;

    RETURN v_id;
end //

delimiter ;

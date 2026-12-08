drop function if exists patient_age;

delimiter //

create function patient_age(Pid int)
returns int
reads sql data
begin
    declare age int;
    declare v_date_naissance date;

    select date_naissance into v_date_naissance
    from Patients
    where id = Pid
    limit 1;

    set age = timestampdiff(year, v_date_naissance, curdate());
    return age;
end //

delimiter ;

select patient_age(5);

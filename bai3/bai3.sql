create table employees (
    id serial primary key,
    name varchar(100),
    position varchar(50),
    salary numeric(10,2)
);

create table employees_log (
    id serial primary key,
    employee_id int,
    operation varchar(10),

    old_name varchar(100),
    old_position varchar(50),
    old_salary numeric(10,2),

    new_name varchar(100),
    new_position varchar(50),
    new_salary numeric(10,2),

    change_time timestamp default now()
);

 create or replace function log_employee_changes()
returns trigger as
$$
begin
    if tg_op = 'INSERT' then
        insert into employees_log(
            employee_id, operation,
            new_name, new_position, new_salary
        )
        values (
            new.id, 'INSERT',
            new.name, new.position, new.salary
        );
        return new;

    elsif tg_op = 'UPDATE' then
        insert into employees_log(
            employee_id, operation,
            old_name, old_position, old_salary,
            new_name, new_position, new_salary
        )
        values (
            new.id, 'UPDATE',
            old.name, old.position, old.salary,
            new.name, new.position, new.salary
        );
        return new;

    elsif tg_op = 'DELETE' then
        insert into employees_log(
            employee_id, operation,
            old_name, old_position, old_salary
        )
        values (
            old.id, 'DELETE',
            old.name, old.position, old.salary
        );
        return old;
    end if;
end;
$$ language plpgsql;

create trigger trg_log_employee
after insert or update or delete on employees
for each row
execute function log_employee_changes();

insert into employees (name, position, salary)
values ('An', 'Dev', 1000);

update employees
set salary = 1500
where id = 1;

delete from employees
where id = 1;

select * from employees_log;
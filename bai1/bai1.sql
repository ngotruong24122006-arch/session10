create table products (
    id serial primary key,
    name varchar(100),
    price numeric(10,2),
    last_modified timestamp default current_timestamp
);

create or replace function update_last_modified()
returns trigger as
$$
begin
    new.last_modified := current_timestamp;
    return new;
end;
$$ language plpgsql;

create trigger trg_update_last_modified
before update on products
for each row
execute function update_last_modified();

insert into products(name,price) values
('máy tính',1000);

select * from products;

update products set price = 1200
where id = 1;
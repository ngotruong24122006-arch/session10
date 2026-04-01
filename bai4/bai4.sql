
create table products (
    id serial primary key,
    name varchar(100),
    stock int
);

create table orders (
    id serial primary key,
    product_id int,
    quantity int
);

create or replace function update_stock()
returns trigger as
$$
begin

    if tg_op = 'INSERT' then
        update products
        set stock = stock - new.quantity
        where id = new.product_id;

        return new;

    elsif tg_op = 'UPDATE' then
        update products
        set stock = stock + old.quantity - new.quantity
        where id = new.product_id;

        return new;

    elsif tg_op = 'DELETE' then
        update products
        set stock = stock + old.quantity
        where id = old.product_id;

        return old;
    end if;
end;
$$ language plpgsql;

create trigger trg_update_stock
after insert or update or delete on orders
for each row
execute function update_stock();

insert into products (name, stock)
values 
('Laptop', 10),
('Mouse', 50);

update orders
set quantity = 5
where id = 1;

delete from orders
where id = 1;

select * from products;
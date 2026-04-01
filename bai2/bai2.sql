create table customers (
    id serial primary key,
    name varchar(100),
    credit_limit numeric(10,2)
);

create table orders (
    id serial primary key,
    customer_id int,
    order_amount numeric(10,2)
);

create or replace function check_credit_limit()
returns trigger as
$$
declare
    total_amount numeric;
    limit_amount numeric;
begin

    select coalesce(sum(order_amount), 0)
    into total_amount
    from orders
    where customer_id = new.customer_id;

    select credit_limit
    into limit_amount
    from customers
    where id = new.customer_id;

    if total_amount + new.order_amount > limit_amount then
        raise exception 'Vuot han muc tin dung! Tong: %, Limit: %',
        total_amount + new.order_amount, limit_amount;
    end if;

    return new;
end;
$$ language plpgsql;

create trigger trg_check_credit
before insert on orders
for each row
execute function check_credit_limit();

insert into customers (name, credit_limit)
values
('Nguyen Van A', 1000),
('Tran Thi B', 500);

insert into orders (customer_id, order_amount)
values (1, 300);

insert into orders (customer_id, order_amount)
values (1, 400);

insert into orders (customer_id, order_amount)
values (1, 500);
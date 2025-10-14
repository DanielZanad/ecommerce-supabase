-- função para calcular total do pedido
create or replace function calculate_order_total(p_order_id uuid) returns numeric language plpgsql as $$
declare v_total numeric := 0;
begin
select coalesce(sum(subtotal), 0) into v_total
from order_items
where order_id = p_order_id;
return round(v_total::numeric, 2);
end;
$$;
-- trigger que atualiza total quando order_items mudam
create or replace function trg_update_order_total() returns trigger language plpgsql as $$ begin perform 1
from orders
where id = new.order_id;
update orders
set total = calculate_order_total(new.order_id),
    updated_at = now()
where id = new.order_id;
return new;
end;
$$;
create trigger trg_order_items_after_insert
after
insert on order_items for each row execute function trg_update_order_total();
create trigger trg_order_items_after_update
after
update on order_items for each row execute function trg_update_order_total();
create trigger trg_order_items_after_delete
after delete on order_items for each row execute function trg_update_order_total();
--  opcional: função para tentar mover status automaticamente (exemplo simples)
create or replace function try_advance_order_status() returns trigger language plpgsql as $$ begin -- exemplo: se total > 0 e status = 'pending' -> 'processing'
    if (
        tg_op = 'UPDATE'
        or tg_op = 'INSERT'
    ) then if (
        exists(
            select 1
            from orders o
            where o.id = new.order_id
                and o.total > 0
                and o.status = 'pending'
        )
    ) then
update orders
set status = 'processing',
    updated_at = now()
where id = new.order_id;
end if;
end if;
return new;
end;
$$;
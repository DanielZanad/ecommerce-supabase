-- resumo de pedidos com items_count
create or replace view order_summary as
select o.id as order_id,
    o.customer_id,
    c.auth_uid,
    c.name as customer_name,
    o.status,
    o.total,
    o.currency,
    o.created_at,
    o.updated_at,
    (
        select count(*)
        from order_items oi
        where oi.order_id = o.id
    ) as items_count
from orders o
    join customers c on c.id = o.customer_id;
-- view de detalhes do pedido com itens
create or replace view order_details as
select o.id as order_id,
    o.customer_id,
    o.status,
    o.total,
    oi.id as order_item_id,
    oi.product_id,
    p.name as product_name,
    oi.quantity,
    oi.unit_price,
    oi.subtotal
from orders o
    join order_items oi on oi.order_id = o.id
    join products p on p.id = oi.product_id;
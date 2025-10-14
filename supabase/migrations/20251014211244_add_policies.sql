alter table customers enable row level security;
alter table orders enable row level security;
alter table order_items enable row level security;
alter table products enable row level security;
-- Policy: customers - owner can select/update their row
create policy "customers_is_owner" on customers for all using (auth.uid() = auth_uid) with check (auth.uid() = auth_uid);
-- Policy: orders - owner can CRUD their orders
create policy "orders_is_owner_select" on orders for
select using (
        exists (
            select 1
            from customers c
            where c.id = orders.customer_id
                and c.auth_uid = auth.uid()
        )
    );
create policy "orders_is_owner_insert" on orders for
insert with check (
        exists (
            select 1
            from customers c
            where c.id = orders.customer_id
                and c.auth_uid = auth.uid()
        )
    );
create policy "orders_is_owner_update" on orders for
update using (
        exists (
            select 1
            from customers c
            where c.id = orders.customer_id
                and c.auth_uid = auth.uid()
        )
    ) with check (
        exists (
            select 1
            from customers c
            where c.id = orders.customer_id
                and c.auth_uid = auth.uid()
        )
    );
-- Policy: order_items - allow access if parent order is owned by user
create policy "order_items_order_owner" on order_items for all using (
    exists (
        select 1
        from orders o
            join customers c on c.id = o.customer_id
        where o.id = order_items.order_id
            and c.auth_uid = auth.uid()
    )
) with check (
    exists (
        select 1
        from orders o
            join customers c on c.id = o.customer_id
        where o.id = order_items.order_id
            and c.auth_uid = auth.uid()
    )
);
-- Policy: products - public read for active products, admin role for writes
create policy "products_public_read" on products for
select using (active = true);
create policy "products_admin_all" on products for all using (
    current_setting('request.jwt.claims.role', true) = 'admin'
) with check (
    current_setting('request.jwt.claims.role', true) = 'admin'
);
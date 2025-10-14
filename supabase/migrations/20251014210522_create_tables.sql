-- Extensions 
create extension if not exists "pgcrypto";
-- customers 
create table if not exists customers (
    id uuid primary key default gen_random_uuid(),
    auth_uid uuid references auth.users(id),
    name text not null,
    email text not null unique,
    phone text,
    created_at timestamptz default now(),
    updated_at timestamptz default now()
);
-- products
create table if not exists products (
    id uuid primary key default gen_random_uuid(),
    name text not null,
    description text,
    price numeric(12, 2) not null check (price >= 0),
    sku text,
    stock integer not null default 0,
    active boolean default true,
    created_at timestamptz default now(),
    updated_at timestamptz default now()
);
-- orders
create type order_status as enum (
    'pending',
    'paid',
    'processing',
    'shipped',
    'completed',
    'cancelled'
);
create table if not exists orders (
    id uuid primary key default gen_random_uuid(),
    customer_id uuid not null references customers(id) on delete cascade,
    status order_status not null default 'pending',
    total numeric(12, 2) not null default 0,
    -- mantemos denormalizado para performance
    currency text not null default 'BRL',
    created_at timestamptz default now(),
    updated_at timestamptz default now()
);
-- order_items
create table if not exists order_items (
    id uuid primary key default gen_random_uuid(),
    order_id uuid not null references orders(id) on delete cascade,
    product_id uuid not null references products(id),
    quantity integer not null check (quantity > 0),
    unit_price numeric(12, 2) not null check (unit_price >= 0),
    subtotal numeric(12, 2) not null,
    created_at timestamptz default now()
);
-- trigger to keep updated_at
create or replace function trigger_set_timestamp() returns trigger language plpgsql as $$ begin new.updated_at = now();
return new;
end;
$$;
create trigger trg_customers_updated_at before
update on customers for each row execute function trigger_set_timestamp();
create trigger trg_products_updated_at before
update on products for each row execute function trigger_set_timestamp();
create trigger trg_orders_updated_at before
update on orders for each row execute function trigger_set_timestamp();
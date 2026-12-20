create table items (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null default auth.uid(),
  name text not null, unit text not null,
  sell_price int not null check (sell_price >= 0),
  min_stock int not null default 0,
  stock int not null default 0 check (stock >= 0),
  cost int not null default 0,
  barcode text,
  created_at timestamptz not null default now()
);
create table purchases (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null default auth.uid(),
  item_id uuid not null references items(id) on delete cascade,
  qty int not null check (qty > 0), unit_cost int not null,
  created_at timestamptz not null default now()
);
create table sales (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null default auth.uid(),
  item_id uuid not null references items(id) on delete cascade,
  qty int not null check (qty > 0),
  sell_price int not null, cost int not null, profit int not null,
  created_at timestamptz not null default now()
);
alter table items enable row level security;
alter table purchases enable row level security;
alter table sales enable row level security;
create policy own_items on items for all using (user_id = auth.uid()) with check (user_id = auth.uid());
create policy own_purchases on purchases for all using (user_id = auth.uid()) with check (user_id = auth.uid());
create policy own_sales on sales for all using (user_id = auth.uid()) with check (user_id = auth.uid());

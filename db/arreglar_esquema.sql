-- =========================================================
-- ARREGLO DEL ESQUEMA DE USUARIOS Y PEDIDOS
-- Pegalo en el SQL Editor de Supabase y apreta Run.
--
-- Por que hace falta:
--   La base tiene las tablas perfiles/pedidos/pedido_items de una
--   version vieja, con ids numericos (bigint). Nuestro codigo usa
--   Supabase Auth, cuyos usuarios tienen id UUID. Por eso el login
--   funciona pero el registro y la compra fallan.
--
-- Este script NO toca categorias, productos ni los usuarios de Auth.
-- Solo borra y vuelve a crear las tres tablas vacias de usuarios/pedidos.
-- =========================================================

begin;

drop table if exists pedido_items cascade;
drop table if exists pedidos cascade;
drop table if exists perfiles cascade;

create table perfiles (
  id     uuid primary key references auth.users(id) on delete cascade,
  nombre text not null,
  rol    text not null default 'cliente' check (rol in ('cliente', 'admin'))
);

create table pedidos (
  id         bigint generated always as identity primary key,
  usuario_id uuid not null references auth.users(id),
  total      numeric(10,2) not null check (total >= 0),
  estado     text not null default 'pendiente'
             check (estado in ('pendiente', 'confirmado', 'cancelado')),
  creado     timestamptz not null default now()
);

create table pedido_items (
  id              bigint generated always as identity primary key,
  pedido_id       bigint not null references pedidos(id) on delete cascade,
  producto_id     bigint not null references productos(id),
  cantidad        int not null check (cantidad > 0),
  precio_unitario numeric(10,2) not null check (precio_unitario >= 0)
);

alter table perfiles     enable row level security;
alter table pedidos      enable row level security;
alter table pedido_items enable row level security;

commit;

-- ===== PERFIL DEL USUARIO DE PRUEBA =====
-- emailtester123@pagina.com
insert into perfiles (id, nombre, rol)
select id, 'Email Tester', 'cliente'
from auth.users
where email = 'emailtester123@pagina.com'
on conflict (id) do nothing;

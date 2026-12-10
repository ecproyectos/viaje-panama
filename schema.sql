-- Viaje a Panamá: esquema de base de datos (Supabase / Postgres)
-- Ya aplicado en el proyecto viaje-panama (correos de Disley y Edilberto en "miembros").

create table public.miembros (
  email text primary key
);

create table public.presupuesto (
  categoria text primary key,
  monto numeric(10,2) not null default 0 check (monto >= 0),
  orden int not null
);

create table public.gastos (
  id uuid primary key default gen_random_uuid(),
  fecha date,
  concepto text not null check (char_length(concepto) <= 120),
  categoria text not null references public.presupuesto(categoria) on update cascade,
  monto numeric(10,2) not null check (monto >= 0),
  pago text check (pago in ('Disley','Edilberto')),
  metodo text check (metodo in ('Efectivo','Tarjeta','Transferencia')),
  notas text check (char_length(notas) <= 200),
  creado_por uuid default auth.uid(),
  created_at timestamptz not null default now()
);

-- Seguridad: solo los correos de "miembros" pueden leer o escribir.
alter table public.miembros enable row level security;
alter table public.presupuesto enable row level security;
alter table public.gastos enable row level security;

create or replace function public.es_miembro() returns boolean
language sql stable security definer set search_path = public as $$
  select exists (select 1 from public.miembros m where lower(m.email) = lower(auth.jwt() ->> 'email'));
$$;

create policy "presupuesto: miembros" on public.presupuesto
  for all to authenticated using (public.es_miembro()) with check (public.es_miembro());
create policy "gastos: miembros" on public.gastos
  for all to authenticated using (public.es_miembro()) with check (public.es_miembro());
-- "miembros" sin políticas: nadie la lee desde la web.

-- Datos iniciales
insert into public.miembros (email) values
  ('losmany70@gmail.com'),
  ('ectamayo13@gmail.com');

insert into public.presupuesto (categoria, monto, orden) values
  ('Vuelos', 850, 1),
  ('Alojamiento', 950, 2),
  ('Comida', 550, 3),
  ('Transporte local', 250, 4),
  ('Cumpleaños de la niña', 100, 5),
  ('Bebé', 150, 6),
  ('Actividades y paseos', 200, 7),
  ('Documentos y seguro', 54, 8),
  ('Compras', 650, 9),
  ('Imprevistos', 300, 10);

insert into public.gastos (concepto, categoria, monto) values
  ('Alojamiento en Panamá', 'Alojamiento', 950),
  ('Pasajes', 'Vuelos', 850),
  ('Seguro médico', 'Documentos y seguro', 54);

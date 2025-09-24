-- Tabla de usuarios
create table if not exists usuarios (
  id bigserial primary key,
  nombre text not null,
  email text unique not null
);

-- Tabla de cargos
create table if not exists cargos (
  id bigserial primary key,
  cargo text not null,
  sueldo numeric(10, 2) not null
);

-- Relación usuario - cargo
create table if not exists cargos_usuarios (
  id bigserial primary key,
  id_usuario bigint references usuarios (id) on delete cascade,
  id_cargo bigint references cargos (id) on delete cascade,
  fecha_inicio date not null
);

-- Tabla de horarios
create table if not exists horarios (
  id bigserial primary key,
  hora_ingreso time not null,
  hora_salida time not null
);

-- Tabla de tickeos
create table if not exists tickeos (
  id bigserial primary key,
  id_usuario bigint references usuarios (id) on delete cascade,
  fecha date not null,
  hora time not null,
  tipo text check (tipo in ('entrada', 'salida')) not null
);

-- Vista con usuarios + cargos (para sueldos y cargos)
create or replace view vista_usuarios_cargos as
select
  u.id,
  u.nombre,
  c.cargo,
  c.sueldo
from
  usuarios u
  join cargos_usuarios cu on u.id = cu.id_usuario
  join cargos c on cu.id_cargo = c.id;

-- Vista de usuarios que llegaron tarde (suponiendo ingreso 08:00:00)
create or replace view vista_usuarios_tarde as
select
  u.id,
  u.nombre,
  t.fecha,
  t.hora as hora_entrada
from
  usuarios u
  join tickeos t on u.id = t.id_usuario
where
  t.tipo = 'entrada'
  and t.hora > '08:00:00';

-- Vista de usuarios que se fueron temprano (suponiendo salida 17:00:00)
create or replace view vista_usuarios_temprano as
select
  u.id,
  u.nombre,
  t.fecha,
  t.hora as hora_salida
from
  usuarios u
  join tickeos t on u.id = t.id_usuario
where
  t.tipo = 'salida'
  and t.hora < '17:00:00';
-- Datos de ejemplo
-- Usuarios
insert into usuarios (nombre, email) values
('Juan Perez', 'juan@empresa.com'),
('Maria Lopez', 'maria@empresa.com'),
('Carlos Gomez', 'carlos@empresa.com');

-- Cargos
insert into cargos (cargo, sueldo) values
('Gerente', 8000),
('Contador', 5000),
('Secretaria', 3000);

-- Relación usuario-cargo
insert into cargos_usuarios (id_usuario, id_cargo, fecha_inicio) values
(1, 1, '2024-01-01'),
(2, 2, '2024-02-01'),
(3, 3, '2024-03-01');

-- Horario general
insert into horarios (hora_ingreso, hora_salida) values
('08:00:00', '17:00:00');

-- Tickeos (entradas/salidas)
insert into tickeos (id_usuario, fecha, hora, tipo) values
(1, '2024-09-20', '08:10:00', 'entrada'),
(1, '2024-09-20', '17:05:00', 'salida'),
(2, '2024-09-20', '07:50:00', 'entrada'),
(2, '2024-09-20', '16:40:00', 'salida'),
(3, '2024-09-20', '08:30:00', 'entrada'),
(3, '2024-09-20', '16:50:00', 'salida');

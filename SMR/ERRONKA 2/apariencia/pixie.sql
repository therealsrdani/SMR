-- base de datos --
CREATE DATABASE pixie;


-- creación de las tablas --

CREATE TABLE horarios (
  id bigint(20) UNSIGNED NOT NULL,
  equipo varchar(150) NOT NULL,
  lunes_jueves varchar(150) NOT NULL,
  viernes varchar(150) NOT NULL,
  modalidad varchar(100) NOT NULL,
  responsable varchar(150) NOT NULL,
  actualizado_en timestamp NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE mensajes_solicitud (
  id bigint(20) UNSIGNED NOT NULL,
  solicitud_id bigint(20) UNSIGNED NOT NULL,
  autor_id int(10) UNSIGNED NOT NULL,
  autor varchar(191) NOT NULL,
  rol varchar(100) NOT NULL,
  mensaje text NOT NULL,
  creada_en timestamp NOT NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE productos (
  id bigint(20) UNSIGNED NOT NULL,
  nombre varchar(150) NOT NULL,
  descripcion text NOT NULL,
  categoria varchar(100) NOT NULL,
  precio decimal(10,2) NOT NULL,
  imagen_url varchar(2048) NOT NULL DEFAULT '',
  disponibilidad varchar(100) NOT NULL DEFAULT 'Disponible',
  creado_en timestamp NOT NULL DEFAULT current_timestamp(),
  actualizado_en timestamp NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE solicitudes_ausencia (
  id bigint(20) UNSIGNED NOT NULL,
  empleado_id int(10) UNSIGNED NOT NULL,
  usuario varchar(191) NOT NULL,
  tipo varchar(50) NOT NULL,
  fecha_inicio date NOT NULL,
  fecha_fin date NOT NULL,
  comentarios text NOT NULL,
  creada_en timestamp NOT NULL DEFAULT current_timestamp(),
  estado enum('enviada','en_revision','cerrada') NOT NULL DEFAULT 'enviada'
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE usuarios (
  id int(10) UNSIGNED NOT NULL,
  usuario varchar(80) NOT NULL,
  password varchar(255) NOT NULL,
  nombre varchar(120) NOT NULL,
  rol varchar(80) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;


-- modificaciones en las tablas --

ALTER TABLE horarios
  ADD PRIMARY KEY (id);

ALTER TABLE mensajes_solicitud
  ADD PRIMARY KEY (id),
  ADD KEY idx_mensajes_solicitud (solicitud_id,creada_en);

ALTER TABLE productos
  ADD PRIMARY KEY (id);

ALTER TABLE solicitudes_ausencia
  ADD PRIMARY KEY (id),
  ADD KEY idx_solicitudes_empleado (empleado_id),
  ADD KEY idx_solicitudes_creada_en (creada_en),
  ADD KEY idx_solicitudes_estado (estado);

ALTER TABLE usuarios
  ADD PRIMARY KEY (id),
  ADD UNIQUE KEY usuario (usuario);

ALTER TABLE horarios
  MODIFY id bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=2;

ALTER TABLE mensajes_solicitud
  MODIFY id bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=8;

ALTER TABLE productos
  MODIFY id bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=2;

ALTER TABLE solicitudes_ausencia
  MODIFY id bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=5;

ALTER TABLE usuarios
  MODIFY id int(10) UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=27;

ALTER TABLE mensajes_solicitud
  ADD CONSTRAINT fk_mensajes_solicitud FOREIGN KEY (solicitud_id) REFERENCES solicitudes_ausencia (id) ON DELETE CASCADE;
COMMIT;


-- inserciones de info en las tablas --

INSERT INTO horarios (id, equipo, lunes_jueves, viernes, modalidad, responsable, actualizado_en) VALUES
(1, 'Team Alpha', '08:00 - 16:00', '07:00 - 15:00', 'Presencial', 'Admin', '2026-12-21 07:00:00'),
(2, 'Team Beta', '09:00 - 17:00', '08:00 - 16:00', 'Remoto', 'Admin', '2026-12-21 07:00:00'),
(3, 'Team Gamma', '10:00 - 18:00', '09:00 - 17:00', 'Híbrido', 'Admin', '2026-12-21 07:00:00');

INSERT INTO mensajes_solicitud (id, solicitud_id, autor_id, autor, rol, mensaje, creada_en) VALUES
(1, 2, 2, 'Administrador', 'Director', 'testing', '2026-10-28 12:01:25'),
(2, 2, 1, 'Nombre del empleado', 'Empleado', 'asd', '2026-10-28 12:02:36'),
(3, 1, 4, 'Daniel Ruiz', 'Director', 'Buenas, vale', '2026-10-29 07:34:19'),
(4, 1, 2, 'Administrador', 'Director', 'test', '2026-10-29 07:35:36'),
(5, 1, 4, 'Daniel Ruiz', 'Director', 'sasdasd', '2026-10-29 09:54:54'),
(6, 1, 1, 'Nombre del empleado', 'Empleado', 'asdasd', '2026-10-29 12:48:29'),
(7, 4, 2, 'Administrador', 'Director', 'asdasd', '2026-10-29 12:49:15');

INSERT INTO productos (id, nombre, descripcion, categoria, precio, imagen_url, disponibilidad, creado_en, actualizado_en) VALUES
(1, 'Pixie 1', 'Logotipo con letras', 'NFT', 15.00, 'https://i.postimg.cc/8Pf6Y0YL/Logotipo-Pixie-Cibertecnologico.png', 'Disponible', '2026-12-21 07:00:00', '2026-12-21 07:00:00');
(2, 'Pixie 2', 'Logotipo sin letras', 'NFT', 10.00, 'https://i.postimg.cc/jSQL004H/Emblema-cibernetico-de-microchip-alado.png', 'Disponible', '2026-12-21 07:00:00', '2026-12-21 07:00:00');

INSERT INTO solicitudes_ausencia (id, empleado_id, usuario, tipo, fecha_inicio, fecha_fin, comentarios, creada_en, estado) VALUES
(1, 1, 'empleado', 'Otro permiso', '2026-10-28', '2026-10-29', 'Tengo médico', '2026-10-28 11:20:15', 'cerrada'),
(2, 1, 'empleado', 'Vacaciones', '2026-10-28', '2026-11-29', 'me voy a madrid', '2026-10-28 11:21:41', 'cerrada'),
(3, 3, 'eva', 'Asunto propio', '2026-11-30', '2026-12-01', 'Tengo que hacer cosas de chicas', '2026-10-28 12:05:34', 'enviada'),
(4, 1, 'empleado', 'Permiso retribuido', '0123-03-12', '3222-03-12', 'asdasd', '2026-10-29 12:48:49', 'en_revision');

INSERT INTO usuarios (id, usuario, password, nombre, rol) VALUES
(1, 'empleado', '$2y$10$bhJ69t25.Lmsfun1uwl7yOVfcarH4Scxy6l5q2Fjdt32EH7bNQI2G', 'Nombre del empleado', 'Empleado'),
(2, 'admin', '$2y$10$yagRgHrnAL5mbU1KaaBanu9t.cYmEu4nRb9PvF2RxnfsB2/6KhaBK', 'Administrador', 'Admin'),
(3, 'eva', '$2y$10$RAkVI275sx97nunKwRd9beEJBJ3IOycFglbvxqJ6hl8OXXvuWnaTG', 'Eva García', 'Director'),
(4, 'dani', '$2y$12$ObII8I52r/RH.xJyUxiFAOsQ.zDDYoy5uVgcSoATaWNtpLDlEO/GC', 'Daniel Ruiz', 'Director'),
(5, 'ane', '$2y$10$wLt3DxplE7N9Sg6gfTpvMez2Es0LS89WYDSKI9ITMD9KFrw.fzAiO', 'Ane Jimenez', 'Director'),
(6, 'salbentak1', '$2y$10$226Z5GmY71mot8WbqrX/5upzCXTgV2BJkmRpP7iUk1isSQ67zqF6O', 'Ventas 1', 'Empleado'),
(7, 'salbentak2', '$2y$10$226Z5GmY71mot8WbqrX/5upzCXTgV2BJkmRpP7iUk1isSQ67zqF6O', 'Ventas 2', 'Empleado'),
(8, 'salbentak3', '$2y$10$226Z5GmY71mot8WbqrX/5upzCXTgV2BJkmRpP7iUk1isSQ67zqF6O', 'Ventas 3', 'Empleado'),
(9, 'salbentak4', '$2y$10$226Z5GmY71mot8WbqrX/5upzCXTgV2BJkmRpP7iUk1isSQ67zqF6O', 'Ventas 4', 'Empleado'),
(10, 'baliabideak1', '$2y$10$IeOXN3Ps9pHIZm9JE51guurDaG3MEVnTxYk6bcXON/xUe8radluzG', 'RRHH 1', 'Gerente'),
(11, 'baliabideak2', '$2y$10$IeOXN3Ps9pHIZm9JE51guurDaG3MEVnTxYk6bcXON/xUe8radluzG', 'RRHH 2', 'Gerente'),
(12, 'baliabideak3', '$2y$10$IeOXN3Ps9pHIZm9JE51guurDaG3MEVnTxYk6bcXON/xUe8radluzG', 'RRHH 3', 'Gerente'),
(13, 'baliabideak4', '$2y$10$IeOXN3Ps9pHIZm9JE51guurDaG3MEVnTxYk6bcXON/xUe8radluzG', 'RRHH 4', 'Gerente'),
(14, 'baliabideak5', '$2y$10$IeOXN3Ps9pHIZm9JE51guurDaG3MEVnTxYk6bcXON/xUe8radluzG', 'RRHH 5', 'Gerente'),
(15, 'admin1', '$2y$10$qtFmzbfz.PwEqhZPKaoere8O8xvLn181d12sfT.D5bm1A9/0fVMZG', 'Admin 1', 'Admin'),
(16, 'admin2', '$2y$10$qtFmzbfz.PwEqhZPKaoere8O8xvLn181d12sfT.D5bm1A9/0fVMZG', 'Admin 2', 'Admin'),
(17, 'admin3', '$2y$10$qtFmzbfz.PwEqhZPKaoere8O8xvLn181d12sfT.D5bm1A9/0fVMZG', 'Admin 3', 'Admin'),
(18, 'empleado1', '$2y$10$KicowLTDE934huG1uThKXuI48pkRDqTMIOki49Qm8mqsWcu3a8BDO', 'Ugaitz Naya', 'Empleado'),
(19, 'empleado2', '$2y$10$KicowLTDE934huG1uThKXuI48pkRDqTMIOki49Qm8mqsWcu3a8BDO', 'Raimon Tortajada', 'Empleado'),
(20, 'empleado3', '$2y$10$KicowLTDE934huG1uThKXuI48pkRDqTMIOki49Qm8mqsWcu3a8BDO', 'Mikel Martinez', 'Empleado'),
(21, 'empleado4', '$2y$10$KicowLTDE934huG1uThKXuI48pkRDqTMIOki49Qm8mqsWcu3a8BDO', 'Ivan Ramirez', 'Empleado'),
(22, 'empleado5', '$2y$10$KicowLTDE934huG1uThKXuI48pkRDqTMIOki49Qm8mqsWcu3a8BDO', 'Josu Lopez', 'Empleado'),
(23, 'guest1', '$2y$10$ZOSLwyn4AsQt281i8q/XRO0QAzroZ2sDoGwu3aHQbn/XNgrZ.C/7y', 'Guest 1', 'Guest'),
(24, 'guest2', '$2y$10$ZOSLwyn4AsQt281i8q/XRO0QAzroZ2sDoGwu3aHQbn/XNgrZ.C/7y', 'Guest 2', 'Guest'),
(25, 'guest3', '$2y$10$ZOSLwyn4AsQt281i8q/XRO0QAzroZ2sDoGwu3aHQbn/XNgrZ.C/7y', 'Guest 3', 'Guest'),
(26, 'guest4', '$2y$10$ZOSLwyn4AsQt281i8q/XRO0QAzroZ2sDoGwu3aHQbn/XNgrZ.C/7y', 'Guest 4', 'Guest');
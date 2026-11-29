-- phpMyAdmin SQL Dump
-- version 5.2.1
-- https://www.phpmyadmin.net/
--
-- Servidor: 127.0.0.1
-- Tiempo de generación: 29-11-2026 a las 18:51:57
-- Versión del servidor: 10.4.32-MariaDB
-- Versión de PHP: 8.2.12

SET SQL_MODE = "NO_AUTO_VALUE_ON_ZERO";
START TRANSACTION;
SET time_zone = "+00:00";


/*!40101 SET @OLD_CHARACTER_SET_CLIENT=@@CHARACTER_SET_CLIENT */;
/*!40101 SET @OLD_CHARACTER_SET_RESULTS=@@CHARACTER_SET_RESULTS */;
/*!40101 SET @OLD_COLLATION_CONNECTION=@@COLLATION_CONNECTION */;
/*!40101 SET NAMES utf8mb4 */;

--
-- Base de datos: `duts_db`
--

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `billeteras`
--

CREATE TABLE `billeteras` (
  `id` int(11) NOT NULL,
  `usuario_id` int(11) NOT NULL,
  `saldo_disponible` decimal(12,2) NOT NULL DEFAULT 0.00,
  `total_acumulado` decimal(12,2) NOT NULL DEFAULT 0.00
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Volcado de datos para la tabla `billeteras`
--

INSERT INTO `billeteras` (`id`, `usuario_id`, `saldo_disponible`, `total_acumulado`) VALUES
(1, 1, 0.00, 0.00),
(2, 3, 30000.00, 70000.00),
(3, 4, 20000.00, 0.00);

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `categorias_eventos`
--

CREATE TABLE `categorias_eventos` (
  `id` int(11) NOT NULL,
  `nombre` varchar(80) NOT NULL,
  `descripcion` varchar(255) DEFAULT NULL,
  `activa` tinyint(1) NOT NULL DEFAULT 1
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Volcado de datos para la tabla `categorias_eventos`
--

INSERT INTO `categorias_eventos` (`id`, `nombre`, `descripcion`, `activa`) VALUES
(1, 'Académico', 'Conferencias y actividades académicas', 1),
(2, 'Tecnológico', 'Talleres y ferias tecnológicas', 1),
(3, 'Deportivo', 'Actividades deportivas', 1),
(4, 'Cultural', 'Actividades culturales', 1),
(5, 'Ambiental', 'Actividades ambientales', 1);

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `evaluaciones_eventos`
--

CREATE TABLE `evaluaciones_eventos` (
  `id` bigint(20) NOT NULL,
  `inscripcion_id` int(11) NOT NULL,
  `calificacion` tinyint(4) NOT NULL,
  `comentario` varchar(500) DEFAULT NULL,
  `fecha` timestamp NOT NULL DEFAULT current_timestamp()
) ;

--
-- Volcado de datos para la tabla `evaluaciones_eventos`
--

INSERT INTO `evaluaciones_eventos` (`id`, `inscripcion_id`, `calificacion`, `comentario`, `fecha`) VALUES
(1, 1, 5, '', '2026-11-13 03:53:35'),
(2, 3, 4, '', '2026-11-13 04:48:25');

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `eventos`
--

CREATE TABLE `eventos` (
  `id` int(11) NOT NULL,
  `titulo` varchar(150) NOT NULL,
  `descripcion` text DEFAULT NULL,
  `tipo` enum('GENERAL','PROFESIONAL') NOT NULL DEFAULT 'GENERAL',
  `lugar` varchar(150) DEFAULT NULL,
  `fecha_inicio` datetime NOT NULL,
  `fecha_fin` datetime DEFAULT NULL,
  `cupos` int(11) NOT NULL DEFAULT 0,
  `costo_duts` decimal(12,2) NOT NULL DEFAULT 0.00,
  `recompensa_duts` decimal(12,2) NOT NULL DEFAULT 0.00,
  `estado` enum('PUBLICADO','CANCELADO','FINALIZADO') NOT NULL DEFAULT 'PUBLICADO',
  `creado_en` timestamp NOT NULL DEFAULT current_timestamp(),
  `categoria` varchar(80) NOT NULL DEFAULT 'General',
  `imagen_url` varchar(255) DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Volcado de datos para la tabla `eventos`
--

INSERT INTO `eventos` (`id`, `titulo`, `descripcion`, `tipo`, `lugar`, `fecha_inicio`, `fecha_fin`, `cupos`, `costo_duts`, `recompensa_duts`, `estado`, `creado_en`, `categoria`, `imagen_url`) VALUES
(1, 'Analisis de Proyectos', '...', 'GENERAL', 'Auditorio', '2026-11-12 22:40:00', NULL, 10, 2000.00, 15000.00, 'PUBLICADO', '2026-11-13 03:10:59', 'General', NULL),
(2, 'ASESORAMIENTO PROFESIONAL', 'ASD', 'PROFESIONAL', 'Auditorio', '2026-11-12 23:41:00', NULL, 10, 5000.00, 50000.00, 'PUBLICADO', '2026-11-13 04:39:51', 'General', 'uploads/6ec390ec3f184afcac4f95e7a3d8a331.png'),
(3, 'xd', 'x', 'GENERAL', 'Auditorio', '2026-11-12 02:10:00', NULL, 5, 1000.00, 5000.00, 'CANCELADO', '2026-11-13 05:02:04', 'Académico', 'uploads/ee7c6ec83b3d4a15aac3544befbaa11f.jpg'),
(4, 'cultura', 'a', 'GENERAL', 'Auditorio', '2026-11-14 00:24:00', NULL, 0, 0.00, 20000.00, 'PUBLICADO', '2026-11-13 05:25:18', 'Cultural', NULL);

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `inscripciones`
--

CREATE TABLE `inscripciones` (
  `id` int(11) NOT NULL,
  `evento_id` int(11) NOT NULL,
  `usuario_id` int(11) NOT NULL,
  `estado` enum('INSCRITO','CANCELADO','ASISTIO') NOT NULL DEFAULT 'INSCRITO',
  `fecha_inscripcion` timestamp NOT NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Volcado de datos para la tabla `inscripciones`
--

INSERT INTO `inscripciones` (`id`, `evento_id`, `usuario_id`, `estado`, `fecha_inscripcion`) VALUES
(1, 1, 3, 'ASISTIO', '2026-11-13 03:12:35'),
(3, 2, 3, 'ASISTIO', '2026-11-13 04:40:10'),
(4, 4, 3, 'INSCRITO', '2026-11-13 05:25:58');

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `inscripciones_eventos`
--

CREATE TABLE `inscripciones_eventos` (
  `id` int(11) NOT NULL,
  `evento_id` int(11) NOT NULL,
  `usuario_id` int(11) NOT NULL,
  `asistencia` enum('PENDIENTE','ASISTIO','NO_ASISTIO','CANCELADA') NOT NULL DEFAULT 'PENDIENTE',
  `fecha_inscripcion` timestamp NOT NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `insignias`
--

CREATE TABLE `insignias` (
  `id` int(11) NOT NULL,
  `nombre` varchar(100) NOT NULL,
  `descripcion` varchar(255) NOT NULL,
  `minimo_duts` decimal(12,2) NOT NULL DEFAULT 0.00
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Volcado de datos para la tabla `insignias`
--

INSERT INTO `insignias` (`id`, `nombre`, `descripcion`, `minimo_duts`) VALUES
(1, 'Primeros pasos', 'Acumula tus primeros 1.000 DUTS', 1000.00),
(2, 'Participante activo', 'Acumula 10.000 DUTS', 10000.00),
(3, 'Compromiso UTS', 'Acumula 25.000 DUTS', 25000.00),
(4, 'Meta cercana', 'Acumula 50.000 DUTS', 50000.00),
(5, 'Meta alcanzada', 'Alcanza 70.000 DUTS', 70000.00);

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `movimientos`
--

CREATE TABLE `movimientos` (
  `id` bigint(20) NOT NULL,
  `usuario_id` int(11) NOT NULL,
  `tipo` enum('ABONO','TRANSFERENCIA_ENVIO','TRANSFERENCIA_RECIBO','PAGO_EVENTO','AJUSTE_CREDITO','AJUSTE_DEBITO') NOT NULL,
  `monto` decimal(12,2) NOT NULL,
  `descripcion` varchar(255) DEFAULT NULL,
  `referencia` varchar(80) DEFAULT NULL,
  `fecha` timestamp NOT NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Volcado de datos para la tabla `movimientos`
--

INSERT INTO `movimientos` (`id`, `usuario_id`, `tipo`, `monto`, `descripcion`, `referencia`, `fecha`) VALUES
(4, 3, 'ABONO', 15000.00, 'Recompensa por asistencia verificada', 'EVENTO-1', '2026-11-13 03:42:55'),
(5, 3, 'AJUSTE_CREDITO', 5000.00, 'Ajuste administrativo DUTS', NULL, '2026-11-13 03:52:20'),
(6, 3, 'ABONO', 50000.00, 'Recompensa por asistencia verificada', 'EVENTO-2', '2026-11-13 04:42:46'),
(7, 3, 'AJUSTE_DEBITO', 20000.00, 'Ajuste administrativo DUTS', NULL, '2026-11-13 05:01:23'),
(8, 3, 'TRANSFERENCIA_ENVIO', 20000.00, 'Transferencia enviada', NULL, '2026-11-13 05:09:38'),
(9, 4, 'TRANSFERENCIA_RECIBO', 20000.00, 'Transferencia recibida', NULL, '2026-11-13 05:09:38');

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `movimientos_duts`
--

CREATE TABLE `movimientos_duts` (
  `id` int(11) NOT NULL,
  `usuario_id` int(11) NOT NULL,
  `evento_id` int(11) NOT NULL,
  `tipo` varchar(30) NOT NULL DEFAULT 'RECOMPENSA_EVENTO',
  `cantidad` decimal(12,2) NOT NULL,
  `descripcion` varchar(255) DEFAULT NULL,
  `fecha_movimiento` timestamp NOT NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `noticias`
--

CREATE TABLE `noticias` (
  `id` int(11) NOT NULL,
  `titulo` varchar(180) NOT NULL,
  `resumen` text DEFAULT NULL,
  `contenido` text DEFAULT NULL,
  `fecha_publicacion` timestamp NOT NULL DEFAULT current_timestamp(),
  `estado` enum('PUBLICADA','OCULTA') NOT NULL DEFAULT 'PUBLICADA'
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Volcado de datos para la tabla `noticias`
--

INSERT INTO `noticias` (`id`, `titulo`, `resumen`, `contenido`, `fecha_publicacion`, `estado`) VALUES
(1, '1000 BECAS EN TEGNOLOGIA', 'Estudie con beca (ing sistemas - ing electronica - ing electromecanica)', 'Estudie con beca (ing sistemas - ing electronica - ing electromecanica)', '2026-11-18 00:26:42', 'PUBLICADA');

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `notificaciones`
--

CREATE TABLE `notificaciones` (
  `id` bigint(20) NOT NULL,
  `usuario_id` int(11) NOT NULL,
  `titulo` varchar(150) NOT NULL,
  `mensaje` varchar(500) NOT NULL,
  `leida` tinyint(1) NOT NULL DEFAULT 0,
  `creada_en` timestamp NOT NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Volcado de datos para la tabla `notificaciones`
--

INSERT INTO `notificaciones` (`id`, `usuario_id`, `titulo`, `mensaje`, `leida`, `creada_en`) VALUES
(3, 3, 'Ganaste DUTS', 'Se acreditaron 15000.00 DUTS por tu asistencia.', 0, '2026-11-13 03:42:55'),
(4, 3, 'Ganaste DUTS', 'Se acreditaron 50000.00 DUTS por tu asistencia.', 0, '2026-11-13 04:42:46');

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `recuperacion_tokens`
--

CREATE TABLE `recuperacion_tokens` (
  `id` bigint(20) NOT NULL,
  `usuario_id` int(11) NOT NULL,
  `token_hash` char(64) NOT NULL,
  `vence_en` datetime NOT NULL,
  `usado` tinyint(1) NOT NULL DEFAULT 0,
  `creado_en` timestamp NOT NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Volcado de datos para la tabla `recuperacion_tokens`
--

INSERT INTO `recuperacion_tokens` (`id`, `usuario_id`, `token_hash`, `vence_en`, `usado`, `creado_en`) VALUES
(1, 3, '37524ea3a9690c306f05f0da3376567dbd484b79a83b035459108f48cc9efd61', '2026-11-14 18:20:00', 0, '2026-11-14 22:50:00'),
(2, 1, '81a07df60d5ef020ee5dfbcd4cd8e89931e416679347bf45557614754ae7ec62', '2026-11-14 18:22:12', 1, '2026-11-14 22:52:12'),
(3, 3, 'aaccf60bb119f5bcbcbbf904cea3abcfe8bb7edd070895a5ef2c3e161a67df63', '2026-11-14 18:24:06', 1, '2026-11-14 22:54:06'),
(4, 1, '4c3935dd5f22bde5777273cb7766e91e681bdce51c4940c9d283c0aa0c483101', '2026-11-29 12:51:40', 0, '2026-11-29 17:21:40'),
(5, 3, '7a00afd195af918615693eed817db01824c0d9b27880d202baa05f0c148e3d24', '2026-11-29 12:51:50', 0, '2026-11-29 17:21:50');

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `solicitudes_soporte`
--

CREATE TABLE `solicitudes_soporte` (
  `id` bigint(20) NOT NULL,
  `usuario_id` int(11) NOT NULL,
  `asunto` varchar(150) NOT NULL,
  `mensaje` text NOT NULL,
  `estado` enum('ABIERTA','EN_PROCESO','CERRADA') NOT NULL DEFAULT 'ABIERTA',
  `creada_en` timestamp NOT NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Volcado de datos para la tabla `solicitudes_soporte`
--

INSERT INTO `solicitudes_soporte` (`id`, `usuario_id`, `asunto`, `mensaje`, `estado`, `creada_en`) VALUES
(1, 3, 'no ingreso a eventos', 'no me deja ingresar a los eventos ayudaaaa', 'CERRADA', '2026-11-14 22:41:43');

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `usuarios`
--

CREATE TABLE `usuarios` (
  `id` int(11) NOT NULL,
  `documento` varchar(30) NOT NULL,
  `nombres` varchar(100) NOT NULL,
  `apellidos` varchar(100) NOT NULL,
  `correo` varchar(150) NOT NULL,
  `contrasena_hash` varchar(255) NOT NULL,
  `programa` varchar(120) DEFAULT NULL,
  `semestre` tinyint(4) DEFAULT NULL,
  `rol` enum('ESTUDIANTE','ADMINISTRADOR') NOT NULL DEFAULT 'ESTUDIANTE',
  `estado` enum('ACTIVO','INACTIVO') NOT NULL DEFAULT 'ACTIVO',
  `fecha_registro` timestamp NOT NULL DEFAULT current_timestamp(),
  `foto_url` varchar(255) DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Volcado de datos para la tabla `usuarios`
--

INSERT INTO `usuarios` (`id`, `documento`, `nombres`, `apellidos`, `correo`, `contrasena_hash`, `programa`, `semestre`, `rol`, `estado`, `fecha_registro`, `foto_url`) VALUES
(1, '1098812928', 'Brayan Stiven', 'Navas Anaya', 'bnavas@uts.edu.co', 'zjWOGo3jduqeRsM7cd9EDQ==:awC6z0AzyXvcXYpCt1hwvmA9eyFffc0MtoNRkGOy3LY=', NULL, NULL, 'ADMINISTRADOR', 'ACTIVO', '2026-11-11 05:06:08', NULL),
(3, '1096700565', 'Brayan', 'Navas', 'navas@uts.edu.co', 'n1aYvkkje+yj//cImuPd6g==:y3WlsKwbe5o8GIK2CPFWb5NjmM3nYxJH7OU2O6E6TBI=', 'Tecnología en Desarrollo de Sistemas Informáticos', 5, 'ESTUDIANTE', 'ACTIVO', '2026-11-13 03:12:21', 'uploads/e08ab309d5304dd8bc25c9c4c4c0622d.jpg'),
(4, '1000000000', 'x', 'x', 'estudiante@correo.uts.edu.co', 'vXgusGQ+IZ/bhpI1nmayEw==:vIVFYOKjKWT6kP2XXgtzpqsdCO7aIagEekHy/bdy5Mk=', NULL, NULL, 'ESTUDIANTE', 'ACTIVO', '2026-11-13 05:09:12', NULL);

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `usuario_insignias`
--

CREATE TABLE `usuario_insignias` (
  `id` bigint(20) NOT NULL,
  `usuario_id` int(11) NOT NULL,
  `insignia_id` int(11) NOT NULL,
  `obtenida_en` timestamp NOT NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Volcado de datos para la tabla `usuario_insignias`
--

INSERT INTO `usuario_insignias` (`id`, `usuario_id`, `insignia_id`, `obtenida_en`) VALUES
(1, 3, 1, '2026-11-13 03:42:55'),
(2, 3, 2, '2026-11-13 03:42:55'),
(4, 3, 3, '2026-11-13 04:42:46'),
(5, 3, 4, '2026-11-13 04:42:46'),
(6, 3, 5, '2026-11-13 04:42:46');

--
-- Índices para tablas volcadas
--

--
-- Indices de la tabla `billeteras`
--
ALTER TABLE `billeteras`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `usuario_id` (`usuario_id`);

--
-- Indices de la tabla `categorias_eventos`
--
ALTER TABLE `categorias_eventos`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `nombre` (`nombre`);

--
-- Indices de la tabla `evaluaciones_eventos`
--
ALTER TABLE `evaluaciones_eventos`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `inscripcion_id` (`inscripcion_id`);

--
-- Indices de la tabla `eventos`
--
ALTER TABLE `eventos`
  ADD PRIMARY KEY (`id`);

--
-- Indices de la tabla `inscripciones`
--
ALTER TABLE `inscripciones`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `uq_evento_usuario` (`evento_id`,`usuario_id`),
  ADD KEY `usuario_id` (`usuario_id`);

--
-- Indices de la tabla `inscripciones_eventos`
--
ALTER TABLE `inscripciones_eventos`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `uq_evento_usuario` (`evento_id`,`usuario_id`),
  ADD KEY `usuario_id` (`usuario_id`);

--
-- Indices de la tabla `insignias`
--
ALTER TABLE `insignias`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `nombre` (`nombre`);

--
-- Indices de la tabla `movimientos`
--
ALTER TABLE `movimientos`
  ADD PRIMARY KEY (`id`),
  ADD KEY `idx_mov_usuario_fecha` (`usuario_id`,`fecha`);

--
-- Indices de la tabla `movimientos_duts`
--
ALTER TABLE `movimientos_duts`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `uq_recompensa_evento` (`usuario_id`,`evento_id`),
  ADD KEY `evento_id` (`evento_id`);

--
-- Indices de la tabla `noticias`
--
ALTER TABLE `noticias`
  ADD PRIMARY KEY (`id`);

--
-- Indices de la tabla `notificaciones`
--
ALTER TABLE `notificaciones`
  ADD PRIMARY KEY (`id`),
  ADD KEY `idx_notificaciones_usuario` (`usuario_id`,`leida`,`creada_en`);

--
-- Indices de la tabla `recuperacion_tokens`
--
ALTER TABLE `recuperacion_tokens`
  ADD PRIMARY KEY (`id`),
  ADD KEY `usuario_id` (`usuario_id`),
  ADD KEY `token_hash` (`token_hash`);

--
-- Indices de la tabla `solicitudes_soporte`
--
ALTER TABLE `solicitudes_soporte`
  ADD PRIMARY KEY (`id`),
  ADD KEY `usuario_id` (`usuario_id`);

--
-- Indices de la tabla `usuarios`
--
ALTER TABLE `usuarios`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `documento` (`documento`),
  ADD UNIQUE KEY `correo` (`correo`);

--
-- Indices de la tabla `usuario_insignias`
--
ALTER TABLE `usuario_insignias`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `uq_usuario_insignia` (`usuario_id`,`insignia_id`),
  ADD KEY `insignia_id` (`insignia_id`);

--
-- AUTO_INCREMENT de las tablas volcadas
--

--
-- AUTO_INCREMENT de la tabla `billeteras`
--
ALTER TABLE `billeteras`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=4;

--
-- AUTO_INCREMENT de la tabla `categorias_eventos`
--
ALTER TABLE `categorias_eventos`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=7;

--
-- AUTO_INCREMENT de la tabla `evaluaciones_eventos`
--
ALTER TABLE `evaluaciones_eventos`
  MODIFY `id` bigint(20) NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT de la tabla `eventos`
--
ALTER TABLE `eventos`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=5;

--
-- AUTO_INCREMENT de la tabla `inscripciones`
--
ALTER TABLE `inscripciones`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=5;

--
-- AUTO_INCREMENT de la tabla `inscripciones_eventos`
--
ALTER TABLE `inscripciones_eventos`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT de la tabla `insignias`
--
ALTER TABLE `insignias`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=6;

--
-- AUTO_INCREMENT de la tabla `movimientos`
--
ALTER TABLE `movimientos`
  MODIFY `id` bigint(20) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=10;

--
-- AUTO_INCREMENT de la tabla `movimientos_duts`
--
ALTER TABLE `movimientos_duts`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT de la tabla `noticias`
--
ALTER TABLE `noticias`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=2;

--
-- AUTO_INCREMENT de la tabla `notificaciones`
--
ALTER TABLE `notificaciones`
  MODIFY `id` bigint(20) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=5;

--
-- AUTO_INCREMENT de la tabla `recuperacion_tokens`
--
ALTER TABLE `recuperacion_tokens`
  MODIFY `id` bigint(20) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=6;

--
-- AUTO_INCREMENT de la tabla `solicitudes_soporte`
--
ALTER TABLE `solicitudes_soporte`
  MODIFY `id` bigint(20) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=2;

--
-- AUTO_INCREMENT de la tabla `usuarios`
--
ALTER TABLE `usuarios`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=5;

--
-- AUTO_INCREMENT de la tabla `usuario_insignias`
--
ALTER TABLE `usuario_insignias`
  MODIFY `id` bigint(20) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=7;

--
-- Restricciones para tablas volcadas
--

--
-- Filtros para la tabla `billeteras`
--
ALTER TABLE `billeteras`
  ADD CONSTRAINT `fk_billetera_usuario` FOREIGN KEY (`usuario_id`) REFERENCES `usuarios` (`id`);

--
-- Filtros para la tabla `evaluaciones_eventos`
--
ALTER TABLE `evaluaciones_eventos`
  ADD CONSTRAINT `evaluaciones_eventos_ibfk_1` FOREIGN KEY (`inscripcion_id`) REFERENCES `inscripciones` (`id`);

--
-- Filtros para la tabla `inscripciones`
--
ALTER TABLE `inscripciones`
  ADD CONSTRAINT `inscripciones_ibfk_1` FOREIGN KEY (`evento_id`) REFERENCES `eventos` (`id`),
  ADD CONSTRAINT `inscripciones_ibfk_2` FOREIGN KEY (`usuario_id`) REFERENCES `usuarios` (`id`);

--
-- Filtros para la tabla `inscripciones_eventos`
--
ALTER TABLE `inscripciones_eventos`
  ADD CONSTRAINT `inscripciones_eventos_ibfk_1` FOREIGN KEY (`evento_id`) REFERENCES `eventos` (`id`),
  ADD CONSTRAINT `inscripciones_eventos_ibfk_2` FOREIGN KEY (`usuario_id`) REFERENCES `usuarios` (`id`);

--
-- Filtros para la tabla `movimientos`
--
ALTER TABLE `movimientos`
  ADD CONSTRAINT `movimientos_ibfk_1` FOREIGN KEY (`usuario_id`) REFERENCES `usuarios` (`id`);

--
-- Filtros para la tabla `movimientos_duts`
--
ALTER TABLE `movimientos_duts`
  ADD CONSTRAINT `movimientos_duts_ibfk_1` FOREIGN KEY (`usuario_id`) REFERENCES `usuarios` (`id`),
  ADD CONSTRAINT `movimientos_duts_ibfk_2` FOREIGN KEY (`evento_id`) REFERENCES `eventos` (`id`);

--
-- Filtros para la tabla `notificaciones`
--
ALTER TABLE `notificaciones`
  ADD CONSTRAINT `notificaciones_ibfk_1` FOREIGN KEY (`usuario_id`) REFERENCES `usuarios` (`id`);

--
-- Filtros para la tabla `recuperacion_tokens`
--
ALTER TABLE `recuperacion_tokens`
  ADD CONSTRAINT `recuperacion_tokens_ibfk_1` FOREIGN KEY (`usuario_id`) REFERENCES `usuarios` (`id`);

--
-- Filtros para la tabla `solicitudes_soporte`
--
ALTER TABLE `solicitudes_soporte`
  ADD CONSTRAINT `solicitudes_soporte_ibfk_1` FOREIGN KEY (`usuario_id`) REFERENCES `usuarios` (`id`);

--
-- Filtros para la tabla `usuario_insignias`
--
ALTER TABLE `usuario_insignias`
  ADD CONSTRAINT `usuario_insignias_ibfk_1` FOREIGN KEY (`usuario_id`) REFERENCES `usuarios` (`id`),
  ADD CONSTRAINT `usuario_insignias_ibfk_2` FOREIGN KEY (`insignia_id`) REFERENCES `insignias` (`id`);
COMMIT;

/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
/*!40101 SET CHARACTER_SET_RESULTS=@OLD_CHARACTER_SET_RESULTS */;
/*!40101 SET COLLATION_CONNECTION=@OLD_COLLATION_CONNECTION */;

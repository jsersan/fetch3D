-- phpMyAdmin SQL Dump
-- Versión 5.2.0
-- https://www.phpmyadmin.net/
--
-- Base de datos: `location_selector`
--

SET SQL_MODE = "NO_AUTO_VALUE_ON_ZERO";
START TRANSACTION;
SET time_zone = "+00:00";

/*!40101 SET @OLD_CHARACTER_SET_CLIENT=@@CHARACTER_SET_CLIENT */;
/*!40101 SET @OLD_CHARACTER_SET_RESULTS=@@CHARACTER_SET_RESULTS */;
/*!40101 SET @OLD_COLLATION_CONNECTION=@@COLLATION_CONNECTION */;
/*!40101 SET NAMES utf8mb4 */;

--
-- Base de datos: `location_selector`
--
CREATE DATABASE IF NOT EXISTS `location_selector` DEFAULT CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
USE `location_selector`;

-- --------------------------------------------------------

--
-- Eliminar tablas si existen para evitar conflictos
--

DROP TABLE IF EXISTS `cities`;
DROP TABLE IF EXISTS `regions`;
DROP TABLE IF EXISTS `countries`;

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `countries`
--

CREATE TABLE `countries` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `name` varchar(50) COLLATE utf8mb4_unicode_ci NOT NULL,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Estructura de tabla para la tabla `regions`
--

CREATE TABLE `regions` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `name` varchar(100) COLLATE utf8mb4_unicode_ci NOT NULL,
  `country_id` int(11) NOT NULL,
  PRIMARY KEY (`id`),
  KEY `country_id` (`country_id`),
  CONSTRAINT `regions_ibfk_1` FOREIGN KEY (`country_id`) REFERENCES `countries` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Estructura de tabla para la tabla `cities`
--

CREATE TABLE `cities` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `name` varchar(100) COLLATE utf8mb4_unicode_ci NOT NULL,
  `region_id` int(11) NOT NULL,
  PRIMARY KEY (`id`),
  KEY `region_id` (`region_id`),
  CONSTRAINT `cities_ibfk_1` FOREIGN KEY (`region_id`) REFERENCES `regions` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Volcado de datos para la tabla `countries`
--

INSERT INTO `countries` (`name`) VALUES 
('España'),
('Francia'),
('Alemania');

--
-- Volcado de datos para la tabla `regions` - España
--

INSERT INTO `regions` (`name`, `country_id`) VALUES 
('Andalucía', 1),
('Cataluña', 1),
('Madrid', 1),
('Galicia', 1),
('País Vasco', 1),
('Comunidad Valenciana', 1),
('Castilla y León', 1),
('Castilla-La Mancha', 1),
('Islas Canarias', 1),
('Islas Baleares', 1);

--
-- Volcado de datos para la tabla `regions` - Francia
--

INSERT INTO `regions` (`name`, `country_id`) VALUES 
('Île-de-France', 2),
('Provenza-Alpes-Costa Azul', 2),
('Normandía', 2),
('Bretaña', 2),
('Occitania', 2),
('Nueva Aquitania', 2),
('Auvernia-Ródano-Alpes', 2),
('Gran Este', 2),
('Córcega', 2),
('Países del Loira', 2);

--
-- Volcado de datos para la tabla `regions` - Alemania
--

INSERT INTO `regions` (`name`, `country_id`) VALUES 
('Baviera', 3),
('Berlín', 3),
('Renania del Norte-Westfalia', 3),
('Sajonia', 3),
('Hamburgo', 3),
('Baden-Wurtemberg', 3),
('Hesse', 3),
('Baja Sajonia', 3),
('Brandeburgo', 3),
('Turingia', 3);

--
-- Volcado de datos para la tabla `cities` - Andalucía (España)
--

INSERT INTO `cities` (`name`, `region_id`) VALUES 
('Sevilla', 1),
('Málaga', 1),
('Granada', 1),
('Córdoba', 1),
('Cádiz', 1),
('Almería', 1),
('Huelva', 1),
('Jaén', 1);

--
-- Volcado de datos para la tabla `cities` - Cataluña (España)
--

INSERT INTO `cities` (`name`, `region_id`) VALUES 
('Barcelona', 2),
('Girona', 2),
('Tarragona', 2),
('Lleida', 2),
('Hospitalet de Llobregat', 2),
('Badalona', 2),
('Sabadell', 2),
('Terrassa', 2);

--
-- Volcado de datos para la tabla `cities` - Madrid (España)
--

INSERT INTO `cities` (`name`, `region_id`) VALUES 
('Madrid', 3),
('Alcalá de Henares', 3),
('Móstoles', 3),
('Fuenlabrada', 3),
('Leganés', 3),
('Getafe', 3),
('Alcorcón', 3),
('Torrejón de Ardoz', 3);

--
-- Volcado de datos para la tabla `cities` - Galicia (España)
--

INSERT INTO `cities` (`name`, `region_id`) VALUES 
('Santiago de Compostela', 4),
('A Coruña', 4),
('Vigo', 4),
('Ourense', 4),
('Lugo', 4),
('Pontevedra', 4),
('Ferrol', 4),
('Narón', 4);

--
-- Volcado de datos para la tabla `cities` - País Vasco (España)
--

INSERT INTO `cities` (`name`, `region_id`) VALUES 
('Bilbao', 5),
('San Sebastián', 5),
('Vitoria', 5),
('Barakaldo', 5),
('Getxo', 5),
('Irún', 5),
('Portugalete', 5),
('Santurtzi', 5);

--
-- Volcado de datos para la tabla `cities` - Comunidad Valenciana (España)
--

INSERT INTO `cities` (`name`, `region_id`) VALUES 
('Valencia', 6),
('Alicante', 6),
('Elche', 6),
('Castellón de la Plana', 6),
('Torrevieja', 6),
('Orihuela', 6),
('Benidorm', 6),
('Gandía', 6);

--
-- Volcado de datos para la tabla `cities` - Castilla y León (España)
--

INSERT INTO `cities` (`name`, `region_id`) VALUES 
('Valladolid', 7),
('Burgos', 7),
('Salamanca', 7),
('León', 7),
('Palencia', 7),
('Ávila', 7),
('Segovia', 7),
('Zamora', 7);

--
-- Volcado de datos para la tabla `cities` - Castilla-La Mancha (España)
--

INSERT INTO `cities` (`name`, `region_id`) VALUES 
('Toledo', 8),
('Albacete', 8),
('Ciudad Real', 8),
('Guadalajara', 8),
('Cuenca', 8),
('Talavera de la Reina', 8),
('Puertollano', 8),
('Tomelloso', 8);

--
-- Volcado de datos para la tabla `cities` - Islas Canarias (España)
--

INSERT INTO `cities` (`name`, `region_id`) VALUES 
('Las Palmas de Gran Canaria', 9),
('Santa Cruz de Tenerife', 9),
('La Laguna', 9),
('Arrecife', 9),
('Puerto del Rosario', 9),
('Santa Cruz de la Palma', 9),
('San Sebastián de la Gomera', 9),
('Valverde', 9);

--
-- Volcado de datos para la tabla `cities` - Islas Baleares (España)
--

INSERT INTO `cities` (`name`, `region_id`) VALUES 
('Palma de Mallorca', 10),
('Mahón', 10),
('Ibiza', 10),
('Manacor', 10),
('Ciudadela', 10),
('Santa Eulalia del Río', 10),
('Inca', 10),
('Calviá', 10);

--
-- Volcado de datos para la tabla `cities` - Île-de-France (Francia)
--

INSERT INTO `cities` (`name`, `region_id`) VALUES 
('París', 11),
('Versalles', 11),
('Saint-Denis', 11),
('Boulogne-Billancourt', 11),
('Argenteuil', 11),
('Montreuil', 11),
('Nanterre', 11),
('Créteil', 11);

--
-- Volcado de datos para la tabla `cities` - Provenza-Alpes-Costa Azul (Francia)
--

INSERT INTO `cities` (`name`, `region_id`) VALUES 
('Marsella', 12),
('Niza', 12),
('Aix-en-Provence', 12),
('Cannes', 12),
('Aviñón', 12),
('Antibes', 12),
('Toulon', 12),
('La Seyne-sur-Mer', 12);

--
-- Volcado de datos para la tabla `cities` - Normandía (Francia)
--

INSERT INTO `cities` (`name`, `region_id`) VALUES 
('Rouen', 13),
('Le Havre', 13),
('Caen', 13),
('Cherbourg', 13),
('Évreux', 13),
('Dieppe', 13),
('Lisieux', 13),
('Alençon', 13);

--
-- Volcado de datos para la tabla `cities` - Bretaña (Francia)
--

INSERT INTO `cities` (`name`, `region_id`) VALUES 
('Rennes', 14),
('Brest', 14),
('Quimper', 14),
('Saint-Malo', 14),
('Lorient', 14),
('Vannes', 14),
('Saint-Brieuc', 14),
('Fougères', 14);

--
-- Volcado de datos para la tabla `cities` - Occitania (Francia)
--

INSERT INTO `cities` (`name`, `region_id`) VALUES 
('Toulouse', 15),
('Montpellier', 15),
('Nîmes', 15),
('Perpiñán', 15),
('Albi', 15),
('Béziers', 15),
('Carcasona', 15),
('Narbona', 15);

--
-- Volcado de datos para la tabla `cities` - Nueva Aquitania (Francia)
--

INSERT INTO `cities` (`name`, `region_id`) VALUES 
('Burdeos', 16),
('Limoges', 16),
('Poitiers', 16),
('Bayona', 16),
('Pau', 16),
('La Rochelle', 16),
('Angulema', 16),
('Brive-la-Gaillarde', 16);

--
-- Volcado de datos para la tabla `cities` - Auvernia-Ródano-Alpes (Francia)
--

INSERT INTO `cities` (`name`, `region_id`) VALUES 
('Lyon', 17),
('Grenoble', 17),
('Saint-Étienne', 17),
('Clermont-Ferrand', 17),
('Chambéry', 17),
('Annecy', 17),
('Valence', 17),
('Villeurbanne', 17);

--
-- Volcado de datos para la tabla `cities` - Gran Este (Francia)
--

INSERT INTO `cities` (`name`, `region_id`) VALUES 
('Estrasburgo', 18),
('Reims', 18),
('Metz', 18),
('Mulhouse', 18),
('Nancy', 18),
('Colmar', 18),
('Troyes', 18),
('Charleville-Mézières', 18);

--
-- Volcado de datos para la tabla `cities` - Córcega (Francia)
--

INSERT INTO `cities` (`name`, `region_id`) VALUES 
('Ajaccio', 19),
('Bastia', 19),
('Porto-Vecchio', 19),
('Corte', 19),
('Calvi', 19),
('Propriano', 19),
('L\'Île-Rousse', 19),
('Bonifacio', 19);

--
-- Volcado de datos para la tabla `cities` - Países del Loira (Francia)
--

INSERT INTO `cities` (`name`, `region_id`) VALUES 
('Nantes', 20),
('Angers', 20),
('Le Mans', 20),
('Saint-Nazaire', 20),
('La Roche-sur-Yon', 20),
('Cholet', 20),
('Saumur', 20),
('Laval', 20);

--
-- Volcado de datos para la tabla `cities` - Baviera (Alemania)
--

INSERT INTO `cities` (`name`, `region_id`) VALUES 
('Múnich', 21),
('Núremberg', 21),
('Augsburgo', 21),
('Ratisbona', 21),
('Ingolstadt', 21),
('Würzburg', 21),
('Fürth', 21),
('Erlangen', 21);

--
-- Volcado de datos para la tabla `cities` - Berlín (Alemania)
--

INSERT INTO `cities` (`name`, `region_id`) VALUES 
('Berlín Centro', 22),
('Charlottenburg', 22),
('Spandau', 22),
('Neukölln', 22),
('Kreuzberg', 22),
('Marzahn', 22),
('Pankow', 22),
('Reinickendorf', 22);

--
-- Volcado de datos para la tabla `cities` - Renania del Norte-Westfalia (Alemania)
--

INSERT INTO `cities` (`name`, `region_id`) VALUES 
('Colonia', 23),
('Düsseldorf', 23),
('Dortmund', 23),
('Essen', 23),
('Bonn', 23),
('Duisburgo', 23),
('Bochum', 23),
('Wuppertal', 23);

--
-- Volcado de datos para la tabla `cities` - Sajonia (Alemania)
--

INSERT INTO `cities` (`name`, `region_id`) VALUES 
('Dresden', 24),
('Leipzig', 24),
('Chemnitz', 24),
('Zwickau', 24),
('Görlitz', 24),
('Plauen', 24),
('Bautzen', 24),
('Freiberg', 24);

--
-- Volcado de datos para la tabla `cities` - Hamburgo (Alemania)
--

INSERT INTO `cities` (`name`, `region_id`) VALUES 
('Hamburgo Centro', 25),
('Bergedorf', 25),
('Altona', 25),
('Harburg', 25),
('Wandsbek', 25),
('Eimsbüttel', 25),
('St. Pauli', 25),
('Barmbek', 25);

--
-- Volcado de datos para la tabla `cities` - Baden-Wurtemberg (Alemania)
--

INSERT INTO `cities` (`name`, `region_id`) VALUES 
('Stuttgart', 26),
('Karlsruhe', 26),
('Heidelberg', 26),
('Mannheim', 26),
('Friburgo', 26),
('Ulm', 26),
('Pforzheim', 26),
('Heilbronn', 26);

--
-- Volcado de datos para la tabla `cities` - Hesse (Alemania)
--

INSERT INTO `cities` (`name`, `region_id`) VALUES 
('Frankfurt', 27),
('Wiesbaden', 27),
('Kassel', 27),
('Darmstadt', 27),
('Offenbach', 27),
('Hanau', 27),
('Gießen', 27),
('Marburgo', 27);

--
-- Volcado de datos para la tabla `cities` - Baja Sajonia (Alemania)
--

INSERT INTO `cities` (`name`, `region_id`) VALUES 
('Hannover', 28),
('Brunswick', 28),
('Osnabrück', 28),
('Oldenburg', 28),
('Wolfsburgo', 28),
('Göttingen', 28),
('Hildesheim', 28),
('Salzgitter', 28);

--
-- Volcado de datos para la tabla `cities` - Brandeburgo (Alemania)
--

INSERT INTO `cities` (`name`, `region_id`) VALUES 
('Potsdam', 29),
('Cottbus', 29),
('Frankfurt (Oder)', 29),
('Brandeburgo', 29),
('Oranienburg', 29),
('Falkensee', 29),
('Königs Wusterhausen', 29),
('Bernau', 29);

--
-- Volcado de datos para la tabla `cities` - Turingia (Alemania)
--

INSERT INTO `cities` (`name`, `region_id`) VALUES 
('Erfurt', 30),
('Jena', 30),
('Gera', 30),
('Weimar', 30),
('Gotha', 30),
('Eisenach', 30),
('Nordhausen', 30),
('Suhl', 30);

COMMIT;

/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
/*!40101 SET CHARACTER_SET_RESULTS=@OLD_CHARACTER_SET_RESULTS */;
/*!40101 SET COLLATION_CONNECTION=@OLD_COLLATION_CONNECTION */;

<?php
// Incluir archivo de configuración
require_once 'config.php';

// Permitir el acceso desde cualquier origen
header('Access-Control-Allow-Origin: *');
header('Access-Control-Allow-Methods: GET, POST');
header('Access-Control-Allow-Headers: Content-Type');
header('Content-Type: application/json');

// Verificar si se ha proporcionado un ID de país
if (!isset($_GET['country_id']) || empty($_GET['country_id'])) {
    http_response_code(400);
    echo json_encode(['error' => 'Se requiere el ID del país']);
    exit;
}

$country_id = $_GET['country_id'];

try {
    // Consultar regiones por ID de país
    $stmt = $conn->prepare("SELECT id, name FROM regions WHERE country_id = :country_id ORDER BY name");
    $stmt->bindParam(':country_id', $country_id, PDO::PARAM_INT);
    $stmt->execute();
    $regions = $stmt->fetchAll(PDO::FETCH_ASSOC);
    
    // Devolver los datos en formato JSON
    echo json_encode($regions);
} catch(PDOException $e) {
    // En caso de error, devolver un mensaje de error
    http_response_code(500);
    echo json_encode(['error' => 'Error al obtener regiones: ' . $e->getMessage()]);
}
?>
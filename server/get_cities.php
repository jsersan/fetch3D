<?php
// Incluir archivo de configuración
require_once 'config.php';

// Configurar encabezados
header('Content-Type: application/json; charset=utf-8');
header('Access-Control-Allow-Origin: *');
header('Access-Control-Allow-Methods: GET');
header('Access-Control-Allow-Headers: Content-Type');

// Verificar si se ha proporcionado un ID de región
if (!isset($_GET['region_id']) || empty($_GET['region_id'])) {
    http_response_code(400);
    echo json_encode(['error' => 'Se requiere el ID de la región']);
    exit;
}

$region_id = $_GET['region_id'];

try {
    // Consultar ciudades por ID de región sin duplicados
    $stmt = $conn->prepare("SELECT DISTINCT id, name FROM cities WHERE region_id = :region_id ORDER BY name");
    $stmt->bindParam(':region_id', $region_id, PDO::PARAM_INT);
    $stmt->execute();
    $cities = $stmt->fetchAll(PDO::FETCH_ASSOC);
    
    // Devolver resultado
    echo json_encode($cities);
} catch(PDOException $e) {
    // En caso de error, devolver mensaje
    http_response_code(500);
    echo json_encode(['error' => 'Error al obtener ciudades: ' . $e->getMessage()]);
}
?>
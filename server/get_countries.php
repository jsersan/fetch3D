<?php
// Incluir archivo de configuración
require_once 'config.php';

// Configurar encabezados
header('Content-Type: application/json; charset=utf-8');
header('Access-Control-Allow-Origin: *');
header('Access-Control-Allow-Methods: GET');
header('Access-Control-Allow-Headers: Content-Type');

try {
    // Consultar todos los países sin duplicados
    $stmt = $conn->prepare("SELECT DISTINCT id, name FROM countries ORDER BY name");
    $stmt->execute();
    $countries = $stmt->fetchAll(PDO::FETCH_ASSOC);
    
    // Devolver resultado
    echo json_encode($countries);
} catch(PDOException $e) {
    // En caso de error, devolver mensaje
    http_response_code(500);
    echo json_encode(['error' => 'Error al obtener países: ' . $e->getMessage()]);
}
?>
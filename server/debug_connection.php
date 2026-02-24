<?php
// Mostrar todos los errores
ini_set('display_errors', 1);
ini_set('display_startup_errors', 1);
error_reporting(E_ALL);

// Configuración de la base de datos
$host = 'localhost:8889';
$dbname = 'linked_combos';
$username = 'root';
$password = 'root';

echo "Intentando conectar a la base de datos...<br>";
echo "Host: $host<br>";
echo "DB: $dbname<br>";
echo "Usuario: $username<br>";

// Intentar conectar
try {
    $conn = new PDO("mysql:host=$host;dbname=$dbname", $username, $password);
    // Establecer el modo de error PDO a excepción
    $conn->setAttribute(PDO::ATTR_ERRMODE, PDO::ERRMODE_EXCEPTION);
    echo "<strong style='color:green'>Conexión exitosa!</strong><br>";
    
    // Verificar si las tablas existen
    echo "<h3>Verificando tablas:</h3>";
    
    // Comprobar tabla countries
    $stmt = $conn->query("SHOW TABLES LIKE 'countries'");
    if ($stmt->rowCount() > 0) {
        echo "- Tabla 'countries' encontrada.<br>";
        
        // Contar países
        $countStmt = $conn->query("SELECT COUNT(*) FROM countries");
        $countCountries = $countStmt->fetchColumn();
        echo "  * Hay $countCountries países en la base de datos.<br>";
        
        // Listar países
        $listStmt = $conn->query("SELECT id, name FROM countries");
        $countries = $listStmt->fetchAll(PDO::FETCH_ASSOC);
        echo "  * Países: ";
        foreach ($countries as $country) {
            echo $country['name'] . " (ID: " . $country['id'] . "), ";
        }
        echo "<br>";
    } else {
        echo "- <span style='color:red'>Tabla 'countries' NO encontrada.</span><br>";
    }
    
    // Comprobar tabla regions
    $stmt = $conn->query("SHOW TABLES LIKE 'regions'");
    if ($stmt->rowCount() > 0) {
        echo "- Tabla 'regions' encontrada.<br>";
        
        // Contar regiones
        $countStmt = $conn->query("SELECT COUNT(*) FROM regions");
        $countRegions = $countStmt->fetchColumn();
        echo "  * Hay $countRegions regiones en la base de datos.<br>";
    } else {
        echo "- <span style='color:red'>Tabla 'regions' NO encontrada.</span><br>";
    }
    
} catch(PDOException $e) {
    echo "<strong style='color:red'>Error de conexión: " . $e->getMessage() . "</strong>";
}
?>
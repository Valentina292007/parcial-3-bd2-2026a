<?php
header("Access-Control-Allow-Origin: *");
header("Content-Type: application/json");
header("Access-Control-Allow-Methods: GET, POST");
header("Access-Control-Allow-Headers: Content-Type");

// ===== CONEXIÓN A LA BASE DE DATOS =====
$host     = "localhost";
$usuario  = "root";
$password = "";
$base     = "hotel_brisa";

$conn = new mysqli($host, $usuario, $password, $base);

if ($conn->connect_error) {
    echo json_encode(["error" => "Error de conexión: " . $conn->connect_error]);
    exit();
}

$conn->set_charset("utf8");

// ===== ENRUTADOR =====
$accion = $_GET['accion'] ?? $_POST['accion'] ?? '';

switch ($accion) {

    // =============================================
    // REGISTRAR HUÉSPED + RESERVA (Check-in)
    // =============================================
    case 'registrar_ingreso':
        $datos = json_decode(file_get_contents("php://input"), true);

        $nombre    = $conn->real_escape_string($datos['nombre']);
        $apellido  = $conn->real_escape_string($datos['apellido']);
        $documento = $conn->real_escape_string($datos['documento']);
        $telefono  = $conn->real_escape_string($datos['telefono'] ?? '');
        $email     = $conn->real_escape_string($datos['email'] ?? '');
        $habitacion = intval($datos['habitacion']);
        $f_ingreso  = $conn->real_escape_string($datos['fecha_ingreso']);
        $f_salida   = $conn->real_escape_string($datos['fecha_salida']);

        // 1. Verificar que la habitación existe y está disponible
        $res_hab = $conn->query("SELECT id_habitacion, estado FROM habitaciones WHERE numero = $habitacion");
        if ($res_hab->num_rows === 0) {
            echo json_encode(["error" => "La habitación $habitacion no existe."]);
            exit();
        }
        $hab = $res_hab->fetch_assoc();
        if ($hab['estado'] !== 'disponible') {
            echo json_encode(["error" => "La habitación $habitacion no está disponible."]);
            exit();
        }
        $id_habitacion = $hab['id_habitacion'];

        // 2. Verificar disponibilidad por fechas
        $chk = $conn->query("
            SELECT id_reserva FROM reserva
            WHERE id_habitacion = $id_habitacion
            AND estado IN ('pendiente','activa')
            AND NOT (fecha_salida <= '$f_ingreso' OR fecha_ingreso >= '$f_salida')
        ");
        if ($chk->num_rows > 0) {
            echo json_encode(["error" => "La habitación ya tiene una reserva en esas fechas."]);
            exit();
        }

        // 3. Buscar o crear huésped
        $res_hue = $conn->query("SELECT id_huesped FROM huesped WHERE documento = '$documento'");
        if ($res_hue->num_rows > 0) {
            $id_huesped = $res_hue->fetch_assoc()['id_huesped'];
        } else {
            $conn->query("INSERT INTO huesped (nombre, apellido, documento, telefono, email)
                          VALUES ('$nombre','$apellido','$documento','$telefono','$email')");
            $id_huesped = $conn->insert_id;
        }

        // 4. Crear reserva
        $conn->query("INSERT INTO reserva (id_huesped, id_habitacion, fecha_ingreso, fecha_salida, estado)
                      VALUES ($id_huesped, $id_habitacion, '$f_ingreso', '$f_salida', 'activa')");
        $id_reserva = $conn->insert_id;

        // 5. Cambiar estado de la habitación a ocupada
        $conn->query("UPDATE habitaciones SET estado = 'ocupada' WHERE id_habitacion = $id_habitacion");

        // 6. Registrar acompañantes si los hay
        if (!empty($datos['acompanantes'])) {
            foreach ($datos['acompanantes'] as $ac) {
                $ac_nombre   = $conn->real_escape_string($ac['nombre']);
                $ac_apellido = $conn->real_escape_string($ac['apellido']);
                $ac_doc      = $conn->real_escape_string($ac['documento']);
                $conn->query("INSERT INTO acompanante (id_reserva, nombre, apellido, documento)
                              VALUES ($id_reserva, '$ac_nombre', '$ac_apellido', '$ac_doc')");
            }
        }

        echo json_encode([
            "ok" => true,
            "mensaje" => "Ingreso registrado correctamente.",
            "id_reserva" => $id_reserva
        ]);
        break;

    // =============================================
    // REGISTRAR CONSUMO
    // =============================================
    case 'registrar_consumo':
        $datos = json_decode(file_get_contents("php://input"), true);

        $num_hab  = intval($datos['num_habitacion']);
        $concepto = $conn->real_escape_string($datos['concepto']);
        $valor    = floatval($datos['valor']);

        // Buscar reserva activa de esa habitación
        $res = $conn->query("
            SELECT r.id_reserva FROM reserva r
            JOIN habitaciones h ON r.id_habitacion = h.id_habitacion
            WHERE h.numero = $num_hab AND r.estado = 'activa'
            LIMIT 1
        ");

        if ($res->num_rows === 0) {
            echo json_encode(["error" => "No hay una reserva activa en la habitación $num_hab."]);
            exit();
        }

        $id_reserva = $res->fetch_assoc()['id_reserva'];

        // Buscar id_servicio si coincide
        $res_serv = $conn->query("SELECT id_servicio FROM servicio WHERE nombre LIKE '%$concepto%' LIMIT 1");
        $id_servicio = $res_serv->num_rows > 0 ? $res_serv->fetch_assoc()['id_servicio'] : "NULL";

        $conn->query("INSERT INTO consumo (id_reserva, id_servicio, concepto, valor)
                      VALUES ($id_reserva, $id_servicio, '$concepto', $valor)");

        echo json_encode(["ok" => true, "mensaje" => "Consumo registrado correctamente."]);
        break;

    // =============================================
    // OBTENER CUENTA (para Salida)
    // =============================================
    case 'obtener_cuenta':
        $num_hab = intval($_GET['habitacion']);

        $res = $conn->query("
            SELECT r.id_reserva, r.fecha_ingreso, r.fecha_salida,
                   h.numero, h.precio_noche,
                   hu.nombre, hu.apellido
            FROM reserva r
            JOIN habitaciones h ON r.id_habitacion = h.id_habitacion
            JOIN huesped hu ON r.id_huesped = hu.id_huesped
            WHERE h.numero = $num_hab AND r.estado = 'activa'
            LIMIT 1
        ");

        if ($res->num_rows === 0) {
            echo json_encode(["error" => "No hay reserva activa en la habitación $num_hab."]);
            exit();
        }

        $reserva = $res->fetch_assoc();
        $id_reserva = $reserva['id_reserva'];

        // Calcular días
        $dias = (strtotime($reserva['fecha_salida']) - strtotime($reserva['fecha_ingreso'])) / 86400;
        $total_hab = $dias * $reserva['precio_noche'];

        // Obtener consumos
        $res_con = $conn->query("SELECT concepto, valor FROM consumo WHERE id_reserva = $id_reserva");
        $consumos = [];
        $total_consumos = 0;
        while ($c = $res_con->fetch_assoc()) {
            $consumos[] = $c;
            $total_consumos += $c['valor'];
        }

        echo json_encode([
            "ok" => true,
            "huesped" => $reserva['nombre'] . ' ' . $reserva['apellido'],
            "habitacion" => $reserva['numero'],
            "fecha_ingreso" => $reserva['fecha_ingreso'],
            "fecha_salida" => $reserva['fecha_salida'],
            "dias" => $dias,
            "total_habitacion" => $total_hab,
            "consumos" => $consumos,
            "total_consumos" => $total_consumos,
            "total_general" => $total_hab + $total_consumos,
            "id_reserva" => $id_reserva
        ]);
        break;

    // =============================================
    // GENERAR FACTURA (Checkout)
    // =============================================
    case 'generar_factura':
        $datos = json_decode(file_get_contents("php://input"), true);

        $id_reserva     = intval($datos['id_reserva']);
        $total_hab      = floatval($datos['total_habitacion']);
        $total_consumos = floatval($datos['total_consumos']);
        $total_general  = floatval($datos['total_general']);
        $metodo_pago    = $conn->real_escape_string($datos['metodo_pago']);

        // Guardar factura
        $conn->query("INSERT INTO factura (id_reserva, total_habitacion, total_consumos, total_general, metodo_pago)
                      VALUES ($id_reserva, $total_hab, $total_consumos, $total_general, '$metodo_pago')");

        // Cambiar estado reserva y habitación
        $conn->query("UPDATE reserva SET estado = 'completada' WHERE id_reserva = $id_reserva");
        $conn->query("
            UPDATE habitaciones SET estado = 'disponible'
            WHERE id_habitacion = (SELECT id_habitacion FROM reserva WHERE id_reserva = $id_reserva)
        ");

        echo json_encode(["ok" => true, "mensaje" => "Factura generada. Checkout completado."]);
        break;

    // =============================================
    // OBTENER HABITACIONES
    // =============================================
    case 'obtener_habitaciones':
        $res = $conn->query("
            SELECT h.numero, t.nombre AS tipo, h.precio_noche, h.estado
            FROM habitaciones h
            JOIN tipo_habitacion t ON h.id_tipo = t.id_tipo
            ORDER BY h.numero
        ");
        $habitaciones = [];
        while ($row = $res->fetch_assoc()) {
            $habitaciones[] = $row;
        }
        echo json_encode(["ok" => true, "habitaciones" => $habitaciones]);
        break;

    // =============================================
    // OBTENER ESTADO PARQUEADERO
    // =============================================
    case 'obtener_parqueadero':
        $res = $conn->query("SELECT numero_espacio, estado, placa FROM parqueadero ORDER BY numero_espacio");
        $espacios = [];
        while ($row = $res->fetch_assoc()) {
            $espacios[] = $row;
        }
        echo json_encode(["ok" => true, "espacios" => $espacios]);
        break;

    // =============================================
    // ASIGNAR ESPACIO DE PARQUEADERO
    // =============================================
    case 'asignar_parqueadero':
        $datos     = json_decode(file_get_contents("php://input"), true);
        $habitacion = intval($datos['habitacion']);
        $placa      = $conn->real_escape_string($datos['placa']);

        // Buscar reserva activa de esa habitación
        $res = $conn->query("
            SELECT r.id_reserva, h.numero FROM reserva r
            JOIN habitaciones h ON r.id_habitacion = h.id_habitacion
            WHERE h.numero = $habitacion AND r.estado = 'activa'
            LIMIT 1
        ");

        if ($res->num_rows === 0) {
            echo json_encode(["error" => "No hay reserva activa en la habitación $habitacion."]);
            exit();
        }

        $reserva    = $res->fetch_assoc();
        $id_reserva = $reserva['id_reserva'];

        // El espacio coincide con el número de habitación (101→1, 102→2, etc.)
        $num_hab = $habitacion % 100; // 101→1, 102→2...
        if ($num_hab === 0) $num_hab = 20;

        // Verificar que el espacio esté libre
        $chk = $conn->query("SELECT estado FROM parqueadero WHERE numero_espacio = $num_hab");
        $espacio = $chk->fetch_assoc();

        if ($espacio['estado'] === 'ocupado') {
            echo json_encode(["error" => "El espacio $num_hab ya está ocupado."]);
            exit();
        }

        // Asignar espacio
        $conn->query("UPDATE parqueadero SET estado='ocupado', id_reserva=$id_reserva, placa='$placa' WHERE numero_espacio=$num_hab");

        echo json_encode(["ok" => true, "espacio" => $num_hab, "mensaje" => "Espacio $num_hab asignado correctamente."]);
        break;

    // =============================================
    // REPORTE DE OCUPACIÓN POR FECHAS
    // =============================================
    case 'reporte_ocupacion':
        $desde = $conn->real_escape_string($_GET['desde']);
        $hasta = $conn->real_escape_string($_GET['hasta']);

        $res = $conn->query("
            SELECT h.numero, t.nombre AS tipo,
                   CONCAT(hu.nombre, ' ', hu.apellido) AS huesped,
                   r.fecha_ingreso, r.fecha_salida, r.estado
            FROM reserva r
            JOIN habitaciones h ON r.id_habitacion = h.id_habitacion
            JOIN tipo_habitacion t ON h.id_tipo = t.id_tipo
            JOIN huesped hu ON r.id_huesped = hu.id_huesped
            WHERE NOT (r.fecha_salida < '$desde' OR r.fecha_ingreso > '$hasta')
            ORDER BY r.fecha_ingreso
        ");

        $reservas    = [];
        $completadas = 0;
        $activas     = 0;
        $pendientes  = 0;

        while ($row = $res->fetch_assoc()) {
            $reservas[] = $row;
            if ($row['estado'] === 'completada') $completadas++;
            if ($row['estado'] === 'activa')     $activas++;
            if ($row['estado'] === 'pendiente')  $pendientes++;
        }

        echo json_encode([
            "ok"          => true,
            "total"       => count($reservas),
            "completadas" => $completadas,
            "activas"     => $activas,
            "pendientes"  => $pendientes,
            "reservas"    => $reservas
        ]);
        break;

    default:
        echo json_encode(["error" => "Acción no reconocida."]);
        break;
}

$conn->close();
?>
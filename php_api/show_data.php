<?php
header("Content-Type: application/json; charset=UTF-8");

include "condb.php";

try {
    $sql = "SELECT * FROM equipment";
    $stmt = $conn->prepare($sql);
    $stmt->execute();

    $data = $stmt->fetchAll(PDO::FETCH_ASSOC);

    echo json_encode($data);

} catch (PDOException $e) {
    echo json_encode(["error" => $e->getMessage()]);
}
?>
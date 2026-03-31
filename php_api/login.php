<?php
header('Content-Type: application/json');
include "condb.php";

$username = $_POST['username'] ?? '';
$password = $_POST['password'] ?? '';

try {
    $sql = "SELECT * FROM employees WHERE username = :username AND password = :password";
    $stmt = $conn->prepare($sql);
    $stmt->bindParam(':username', $username);
    $stmt->bindParam(':password', $password);
    $stmt->execute();

    $user = $stmt->fetch(PDO::FETCH_ASSOC);

    if ($user) {
        echo json_encode([
            "status" => "success",
            "username" => $user["username"],
            "name" => $user["first_name"] . " " . $user["last_name"]
        ]);
    } else {
        echo json_encode([
            "status" => "error"
        ]);
    }

} catch (PDOException $e) {
    echo json_encode([
        "status" => "error",
        "message" => $e->getMessage()
    ]);
}
?>
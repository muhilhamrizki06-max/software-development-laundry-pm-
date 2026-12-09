<?php
$host = getenv('LAUNDRIA_DB_HOST') ?: 'localhost';
$user = getenv('LAUNDRIA_DB_USER') ?: 'root';
$password = getenv('LAUNDRIA_DB_PASSWORD');
$password = $password === false ? '' : $password;
$database = getenv('LAUNDRIA_DB_NAME') ?: 'laundria2';
$port = (int)(getenv('LAUNDRIA_DB_PORT') ?: 3306);
$conn = new mysqli($host, $user, $password, $database, $port);
if ($conn->connect_error) { http_response_code(500); die('Koneksi database gagal. Pastikan MySQL aktif dan konfigurasi database benar.'); }
$conn->set_charset('utf8mb4');

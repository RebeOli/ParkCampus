<?php
session_start();
ini_set('display_errors', 1);
error_reporting(E_ALL);
require_once __DIR__ . '/../config/db.php';
require_once __DIR__ . '/../helpers/ResponseHelper.php';

require_once __DIR__ . '/../repositories/ZoneRepository.php';
require_once __DIR__ . '/../controllers/ZoneController.php';
require_once __DIR__ . '/../repositories/UtenteRepository.php';
require_once __DIR__ . '/../controllers/AuthController.php';
try {
    $method = $_SERVER['REQUEST_METHOD'];
    $path = parse_url($_SERVER['REQUEST_URI'], PHP_URL_PATH);
    $base = rtrim(str_replace('\\', '/', dirname($_SERVER['SCRIPT_NAME'])), '/');
    // Con mod_rewrite SCRIPT_NAME e' /blogtw/api/index.php.
    if (strpos($path, $base) !== 0) {
        ResponseHelper::error('Percorso non valido', 404);
        exit;
    }
    $resource = trim(substr($path, strlen($base)), '/');
    if ($resource === 'index.php') {
        $resource = '';
    }

    if ($resource === 'zone') {
        if ($method !== 'GET') {
            header('Allow: GET');
            ResponseHelper::error('Metodo non consentito', 405);
        } else {
            (new ZoneController(new ZoneRepository($db)))->index();
        }
        exit;
    }
    if ($resource === 'login' || $resource === 'sessione' || $resource === 'logout') {
        $auth = new AuthController(new UtenteRepository($db));

        if ($resource === 'login' && $method === 'POST')        $auth->login();
        elseif ($resource === 'sessione' && $method === 'GET')  $auth->sessione();
        elseif ($resource === 'logout' && $method === 'POST')   $auth->logout();
        else {
            ResponseHelper::error('Metodo non consentito', 405);
        }
        exit;
    }

    ResponseHelper::error('Endpoint non trovato', 404);
} catch (mysqli_sql_exception $e) {
    // Gli errori di vincolo sono tipicamente dovuti a ID autore/categoria inesistenti.
    if (in_array($e->getCode(), array(1452, 1062), true)) {
        ResponseHelper::error('Riferimento a un autore o a una categoria non valido', 400);
    } else {
        ResponseHelper::error('Errore del database', 500);
    }
} catch (Throwable $e) {
    ResponseHelper::error('Errore interno del server', 500);
}

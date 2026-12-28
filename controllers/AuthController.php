<?php
class AuthController {
    private $repository;

    public function __construct($repository) {
        $this->repository = $repository;
    }

    public function login() {
        // 1. leggere i dati del form
        $dati = json_decode(file_get_contents('php://input'), true);          // ✅
        $email = strtolower(trim($dati['username'] ?? ''));
        $passwordScritta = $dati['password'] ?? '';

        // 2. chiedere l'utente al repository
        $utente = $this->repository->getUser($email);

        // 3. utente inesistente o password sbagliata
        if (!$utente || !password_verify($passwordScritta, $utente['password_hash'])) {   // ✅ dentro un if
            ResponseHelper::error('Credenziali non valide', 401);
            exit;
        }

        // 4. account sospeso
        if ($utente['stato'] === 'sospeso') {
            ResponseHelper::error('Account sospeso. Contatta il gestore del parcheggio.', 403);
            exit;
        }

        // 5. ricordarsi dell'utente
        session_regenerate_id(true);
        $_SESSION['id_utente'] = $utente['id_utente'];                          // ✅

        // 6. rispondere senza password
        unset($utente['password_hash']);                                        // ✅
        ResponseHelper::json($utente);                                          // ✅
    }
    public function sessione() {
        if (empty($_SESSION['id_utente'])) {        // nessuno è entrato
            ResponseHelper::json(null);
            return;
        }
        $utente = $this->repository->getById($_SESSION['id_utente']);
        unset($utente['password_hash']);
        ResponseHelper::json($utente);
    }

    public function logout() {
        $_SESSION = [];          // svuota l'armadietto
        session_destroy();       // e lo butta via
        http_response_code(204); // "ok, niente da restituire"
    }

}
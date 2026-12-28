<?php
class UtenteRepository {
    private $db;

    public function __construct($db) {
        $this->db = $db;
    }

    public function getUser($email) {
        $sql = 'SELECT * FROM utente WHERE email=?';
        $stmt = $this->db->prepare($sql);
        $stmt->bind_param('s', $email);
        $stmt->execute();
        return $stmt->get_result()->fetch_assoc();
    }

}
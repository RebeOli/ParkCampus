<?php
class AggiornamentoZonaRepository {
    private $db;

    public function __construct($db) {
        $this->db = $db;
    }
//aggiorno la zona, inseguito all'inserimento di una nuova sosta. 
    public function crea($id_zona, $id_utente, $livello) {
        $sql = 'INSERT INTO aggiornamento_zona (id_zona, id_utente, livello) VALUES (?,?,?)'; //si indicano solo le colonne a cui do io un valore, il resto quindi id_sosta, inizio, fine si auto generano. 
        $stmt = $this->db->prepare($sql); 
        //iis, una lettera per parametro, e indica il tipo di parametro. i=numero intero, s=stringa
        $stmt->bind_param('iis', $id_zona, $id_utente, $livello); 
        $stmt->execute(); //spedisce il modulo compilato, quindi ora il database scrive la riga corretta. 
        return $this->db->insert_id; //restituisco l'id della riga che ho appena creato, che servirà al browser
    }
}
<?php
class SostaRepository {
    private $db;

    public function __construct($db) {
        $this->db = $db;
    }

    public function crea($id_utente, $id_zona, $uscita_prevista) {
        $sql = 'INSERT INTO sosta (id_utente, id_zona, uscita_prevista) VALUES (?,?,?)'; //si indicano solo le colonne a cui do io un valore, il resto quindi id_sosta, inizio, fine si auto generano. 
        $stmt = $this->db->prepare($sql); //passo la query (con i 3 spazi vuoti) al database e lo preparo per l'arrivo dei 3 elementi mancanti
        //iis, una lettera per parametro, e indica il tipo di parametro. i=numero intero, s=stringa
        $stmt->bind_param('iis', $id_utente, $id_zona, $uscita_prevista); //passo i 3 valori nell'ordine in cui sono scritti
        $stmt->execute(); //spedisce il modulo compilato, quindi ora il database scrive la riga corretta. 
        return $this->db->insert_id; //restituisco l'id della riga che ho appena creato, che servirà al browser
    }
}
export async function richiestaAPI(path, options = {}) {
    const risposta = await fetch('./api/' + path, { cache: 'no-store', ...options });
    if (risposta.status === 204) return null;
    const dati = await risposta.json();
    if (!risposta.ok) {
        const errore = new Error(dati.errore || 'Errore HTTP: ' + risposta.status);
        errore.status = risposta.status;
        throw errore;
    }
    return dati;
}
export function jsonOptions(method, dati) {
    return { method, headers: { 'Content-Type': 'application/json' }, body: JSON.stringify(dati) };
}

// Adapter: mantiene il contratto dei componenti Vue del laboratorio precedente.
export function adattaZone(z) {
    // l'indice arriva come testo ("1.19") oppure null se non ci sono segnalazioni recenti
    const indice = z.indice_affollamento === null ? null : Number(z.indice_affollamento);

    // soglie scritte nei commenti del database
    let livello;
    if (z.stato === 'chiusa')  livello = 'chiusa';        // la chiusura vale prima di tutto
    else if (indice === null)  livello = 'nessun_dato';
    else if (indice < 0.5)     livello = 'libera';
    else if (indice <= 1.5)    livello = 'quasi_piena';
    else                       livello = 'piena';

    return { 
        id: Number(z.id_zone), 
        nome: z.nome, 
        livello: livello,
        ultimaSegnalazione: z.ultima_segnalazione, 
        autoInUscita: Number(z.auto_in_uscita)
    };
}

export async function caricaZone() {
    return (await richiestaAPI('zone'))
    .map(adattaZone); 
}

export const modifiche = Vue.ref(0);
export async function caricaImmagine(file) {
    const body = new FormData(); body.append('immagine', file);
    return (await richiestaAPI('immagini', {method:'POST', body})).imgarticolo;
}

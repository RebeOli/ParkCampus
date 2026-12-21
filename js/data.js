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
export function adattaArticolo(a) {
    return { id: Number(a.idarticolo), titolo: a.titoloarticolo, testo: a.testoarticolo,
        anteprima: a.anteprimaarticolo, data: new Date(a.dataarticolo + 'T12:00:00').toLocaleDateString('it-IT', {day:'numeric', month:'long', year:'numeric'}),
        dataISO: a.dataarticolo, immagine: './img/' + encodeURIComponent(a.imgarticolo), nomeImmagine: a.imgarticolo,
        autore: a.nomeautore, idautore: Number(a.idautore), categorie: a.categorie ? a.categorie.split(', ') : [],
        idcategorie: a.idcategorie ? a.idcategorie.split(',').map(Number) : [] };
}
export function ordinaArticoliPerData(articoli) {
    return [...articoli].sort((a,b) => b.dataISO.localeCompare(a.dataISO) || b.id-a.id);
}
export async function caricaArticoli() { return (await richiestaAPI('articoli')).map(adattaArticolo); }
export async function caricaArticolo(id) {
    try { return adattaArticolo(await richiestaAPI('articoli/' + id)); }
    catch(e) { if(e.status === 404) return null; throw e; }
}
export async function caricaAutori() {
    const [autori, articoli] = await Promise.all([richiestaAPI('autori'), caricaArticoli()]);
    return autori.map(a => ({nome:a.nome, cognome:'', email:a.username,
        argomenti:[...new Set(articoli.filter(x=>x.idautore===Number(a.idautore)).flatMap(x=>x.categorie))].join(', ')}));
}
export async function ultimiArticoli(numero = 2) { return ordinaArticoliPerData(await caricaArticoli()).slice(0,numero); }
export async function articoliCategoria(categoria) {
    return ordinaArticoliPerData((await caricaArticoli()).filter(a=>a.categorie.some(c=>c.toLowerCase()===categoria.toLowerCase())));
}
export const modifiche = Vue.ref(0);
export async function caricaImmagine(file) {
    const body = new FormData(); body.append('immagine', file);
    return (await richiestaAPI('immagini', {method:'POST', body})).imgarticolo;
}

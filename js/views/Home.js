import { ultimiArticoli } from "../data.js";
import { ListaArticoli } from "../components/ListaArticoli.js";

export const Home = {
    components: { ListaArticoli },
    data() { return { articoli: [], caricamento: true, errore: null }; },
    async mounted() {
        try { this.articoli = await ultimiArticoli(2); }
        catch (e) { console.error(e); this.errore = "Impossibile caricare i dati. Riprova più tardi."; }
        finally { this.caricamento = false; }
    },
    template: `<h2>Ultimi articoli</h2>
        <p v-if="caricamento" class="stato">Caricamento articoli...</p>
        <p v-else-if="errore" class="errore-caricamento">{{ errore }}</p>
        <p v-else-if="!articoli.length" class="stato">Nessun articolo disponibile.</p>
        <lista-articoli v-else :articoli="articoli" />`
};

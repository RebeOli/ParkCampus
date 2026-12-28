import { caricaZone } from "../data.js";
import { ListaZone } from '../components/ListaZone.js';

export const Home = {
    components: { ListaZone },
    data() { return { zone: [], caricamento: true, errore: null }; },
    async mounted() {
        try { this.zone = await caricaZone(); }
        catch (e) { console.error(e); this.errore = "Impossibile caricare i dati. Riprova più tardi."; }
        finally { this.caricamento = false; }
    },
    template: `<h2>Zone</h2>
        <p v-if="caricamento" class="stato">Caricamento zone...</p>
        <p v-else-if="errore" class="errore-caricamento">{{ errore }}</p>
        <lista-zone v-else :zone="zone" />`
};

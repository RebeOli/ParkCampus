export const Zone = {
    props: { articoli: { type: Array, required: true } },
    methods: {
        riassunto(testo) {
            return testo.length > 160 ? testo.slice(0, 160) + "..." : testo;
        }
    },
    template: `
        <div class="zone">
            <article v-for="articolo in articoli" :key="articolo.id">
                <img :src="articolo.immagine" alt="">
                <h3>{{ articolo.titolo }}</h3>
                <p>{{ articolo.data }} {{ articolo.autore }}</p>
                <p>{{ riassunto(articolo.testo) }}</p>
                <p v-if="articolo.categorie?.length" class="categorie">
                    Categorie:
                    <router-link v-for="categoria in articolo.categorie"
                        :key="categoria" :to="'/categoria/' + categoria">
                        {{ categoria }}
                    </router-link>
                </p>
                <router-link :to="'/articolo/' + articolo.id">Leggi tutto</router-link>
            </article>
        </div>
    `
};

// Per ogni livello: il testo e le classi Tailwind dei colori
const STATI = {
    libera:      { testo: 'Libera',         classi: 'bg-green-100 text-green-800' },
    quasi_piena: { testo: 'Quasi piena',    classi: 'bg-amber-100 text-amber-800' },
    piena:       { testo: 'Piena',          classi: 'bg-red-100 text-red-800' },
    nessun_dato: { testo: 'Nessun dato',    classi: 'bg-gray-100 text-gray-700' },
    chiusa:      { testo: 'Chiusa',         classi: 'bg-gray-100 text-gray-700' }
};

export const ListaZone = {
    props: {
        zone: { type: Array, required: true }
    },
    methods: {
        stato(livello) {
            return STATI[livello];
        }
    },
    template: `
        <ul class="grid grid-cols-2 gap-3">
            <li v-for="zona in zone" :key="zona.id"
                class="p-4 rounded-xl"
                :class="stato(zona.livello).classi">
                <h3 class="text-lg font-bold">{{ zona.nome }}</h3>
                <p class="mt-2 flex items-center gap-1 font-bold">
                    {{ stato(zona.livello).testo }}
                </p>
            </li>
        </ul>
    `
};
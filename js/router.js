import { auth } from './auth.js';
import { GestioneArticoli } from './views/GestioneArticoli.js';
import { NuovoArticolo } from './views/NuovoArticolo.js';
import { ModificaArticolo } from './views/ModificaArticolo.js';
import { Home } from "./views/Home.js";
import { Archivio } from "./views/Archivio.js";
import { Categoria } from "./views/Categoria.js";
import { DettaglioArticolo } from "./views/DettaglioArticolo.js";
import { Contatti } from "./views/Contatti.js";
import { Login } from "./views/Login.js";
import { NonTrovata } from "./views/NonTrovata.js";
const { createRouter, createWebHashHistory } = VueRouter;
export const router = createRouter({
    history: createWebHashHistory(),
    routes: [
        { path: "/", component: Home },
        { path: "/archivio", component: Archivio },
        { path: "/contatti", component: Contatti },
        { path: "/login", component: Login },
        { path: "/categoria/:categoria", component: Categoria, props: true },
        { path: "/articolo/:id([1-9]\\d*)", component: DettaglioArticolo, props: true },
        { path: "/gestione", component: GestioneArticoli, meta:{requiresAuth:true} },
        { path: "/gestione/nuovo", component: NuovoArticolo, meta:{requiresAuth:true} },
        { path: "/gestione/modifica/:id", component: ModificaArticolo, props:true, meta:{requiresAuth:true} },
        { path: "/:pathMatch(.*)*", component: NonTrovata }
    ]
});

router.beforeEach(to => { if(to.meta.requiresAuth && !auth.utente) return "/login"; });

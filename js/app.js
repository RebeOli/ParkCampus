//Creazione istanza Vue, registrazione router e mount
import { router } from './router.js';
import { auth, ripristinaSessione, logout } from './auth.js';
//import { Sidebar } from './components/Sidebar.js';
try { await ripristinaSessione(); } catch(e) { console.error(e); }
const app = Vue.createApp({ 
    components:{}, 
    data(){return {auth, errore:''};}, 
    methods:{
        async esci(){
            try{
                await logout(); 
                await this.$router.push('/login');
            }catch(e){
                this.errore=e.message;
            }
        }
    } 
});
app.use(router);
app.mount('#app');
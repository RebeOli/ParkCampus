import { login, auth } from '../auth.js';
export const Login = {
    data() { return { email: "", password: "", errori: {},}; },
    methods: {
        async invia() {
            this.errori = {}; 
            const email = this.email.trim().toLowerCase();
            if (!email) this.errori.email = "Email obbligatoria.";
            else if (!email.endsWith("@studio.unibo.it") && !email.endsWith("@unibo.it"))
            this.errori.email = "Usa la tua email istituzionale (@studio.unibo.it o @unibo.it).";
            if (!this.password) this.errori.password = "Password obbligatoria.";
            
            else if (this.password.length < 8) this.errori.password = "La password deve contenere almeno 8 caratteri.";
            if (!Object.keys(this.errori).length) {
                try { await login(this.email.trim(), this.password);
                    await login(email, this.password);
                    if (auth.utente.ruolo === 'gestore') await this.$router.push('/gestore');
                    else await this.$router.push('/'); }
                catch(e) { this.errori.login = e.message; }
            }
        }
    },
    template: `<h2>Login</h2>
        <form action="#" method="post" @submit.prevent="invia" novalidate>
            <ul>
                <li><label for="email">Email:</label><input type="text" id="email" name="email" autocomplete="email" v-model="email" :aria-invalid="!!errori.email" :aria-describedby="errori.email ? 'errore-email' : undefined"><span v-if="errori.email" id="errore-email" class="errore">{{ errori.email }}</span></li>
                <li><label for="password">Password:</label><input type="password" id="password" name="password" autocomplete="current-password" v-model="password" :aria-invalid="!!errori.password" :aria-describedby="errori.password ? 'errore-password' : undefined"><span v-if="errori.password" id="errore-password" class="errore">{{ errori.password }}</span></li>
                <li><input type="submit" value="Invia"></li>
            </ul>
        </form>
        <p v-if="errori.login" class="errore" role="alert">{{ errori.login }}</p>`
};

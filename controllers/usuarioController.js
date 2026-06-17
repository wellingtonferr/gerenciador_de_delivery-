const db = require('../config/db');

// Exibe a tela de login
exports.exibirLogin = (req, res) => {
    res.render('login');
};

// Processa o login autenticando contra a tabela Usuario
exports.autenticar = async (req, res) => {
    const { email, senha } = req.body;
    try {
        // Busca o usuário e junta com o nome do perfil de acesso (Segurança)
        const [usuarios] = await db.query(
            `SELECT u.*, p.nome_perfil 
             FROM Usuario u 
             JOIN Perfil_Acesso p ON u.id_perfil = p.id_perfil 
             WHERE u.email = ? AND u.senha_hash = ?`, 
            [email, senha]
        );

        if (usuarios.length > 0) {
            // Salva o usuário inteiro na sessão da aplicação
            req.session.usuarioLogado = usuarios[0];
            res.redirect('/');
        } else {
            res.render('login', { erro: 'Usuário ou senha incorretos!' });
        }
    } catch (err) {
        res.status(500).send("Erro no login: " + err.message);
    }
};

// Faz o logout do sistema
exports.logout = (req, res) => {
    req.session.destroy();
    res.redirect('/login');
};
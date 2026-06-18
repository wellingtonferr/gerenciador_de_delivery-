const db = require('../config/db');
const multer = require('multer');
const path = require('path');

// Configuração de onde as fotos serão salvas
const storage = multer.diskStorage({
    destination: 'uploads/',
    filename: (req, file, cb) => {
        cb(null, Date.now() + path.extname(file.originalname)); // Ex: 16900000.jpg
    }
});
exports.upload = multer({ storage }).single('imagem');

exports.listarCardapio = async (req, res) => {
    try {
        // Só mostra no cardápio os produtos que NÃO foram excluídos (ativo_global = 1)
        const [produtos] = await db.query('SELECT * FROM Produto WHERE ativo_global = 1');
        const [plataformas] = await db.query('SELECT * FROM Plataforma');
        const [vinculos] = await db.query('SELECT * FROM Produto_Plataforma');

        produtos.forEach(prod => {
            prod.plataformas = plataformas.map(plat => {
                const vinculo = vinculos.find(v => v.id_produto === prod.id_produto && v.id_plataforma === plat.id_plataforma);
                return {
                    id_plataforma: plat.id_plataforma,
                    nome: plat.nome,
                    ativo: vinculo ? vinculo.ativo_na_plataforma : false
                };
            });
        });

        res.render('cardapio', { produtos });
    } catch (err) {
        res.status(500).send("Erro ao carregar cardápio: " + err.message);
    }
};

exports.telaNovoProduto = (req, res) => {
    res.render('novo_produto');
};

exports.adicionarProduto = async (req, res) => {
    try {
        const { nome, descricao, preco } = req.body;
        // Pega o caminho da foto salva no PC
        const imagem_url = req.file ? '/uploads/' + req.file.filename : 'https://placehold.co/100x100?text=Sem+Foto';
        
        await db.query('CALL sp_novo_produto(?, ?, ?, ?)', [nome, descricao, preco, imagem_url]);
        res.redirect('/cardapio');
    } catch (err) {
        res.status(500).send("Erro ao salvar produto: " + err.message);
    }
};

exports.alternarDisponibilidade = async (req, res) => {
    try {
        const { id_produto, id_plataforma, status_atual } = req.body;
        const novo_status = status_atual === '1' ? 0 : 1; 
        
        await db.query(
            'UPDATE Produto_Plataforma SET ativo_na_plataforma = ? WHERE id_produto = ? AND id_plataforma = ?',
            [novo_status, id_produto, id_plataforma]
        );
        res.redirect('/cardapio');
    } catch (err) {
        res.status(500).send("Erro: " + err.message);
    }
};

exports.excluirProduto = async (req, res) => {
    try {
        const { id_produto } = req.body;
        const id_usuario = req.session.usuarioLogado.id_usuario;
        
        // Chama a nossa nova Procedure de Exclusão Segura
        await db.query('CALL sp_excluir_produto(?, ?)', [id_produto, id_usuario]);
        res.redirect('/cardapio');
    } catch (err) {
        res.status(500).send("Erro ao excluir produto: " + err.message);
    }
};
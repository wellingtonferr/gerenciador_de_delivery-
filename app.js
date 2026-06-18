const express = require('express');
const session = require('express-session');
const app = express();
const pedidoController = require('./controllers/pedidoController');
const usuarioController = require('./controllers/usuarioController');
const cardapioController = require('./controllers/cardapioController'); // <-- IMPORT NOVO

app.set('view engine', 'ejs');
app.use('/uploads', express.static('uploads'));
app.use(express.urlencoded({ extended: true }));

app.use(session({
    secret: 'chave-secreta-do-delivery',
    resave: false,
    saveUninitialized: false
}));

// Rotas Públicas
app.get('/login', usuarioController.exibirLogin);
app.post('/login', usuarioController.autenticar);
app.get('/logout', usuarioController.logout);

// Rotas Protegidas - Pedidos e Relatórios
app.get('/', pedidoController.protegerRota, pedidoController.listarPainelCozinha);
app.post('/atualizar', pedidoController.protegerRota, pedidoController.atualizarStatus);
app.get('/pedido/detalhes/:id', pedidoController.protegerRota, pedidoController.verDetalhesPedido);
app.get('/faturamento', pedidoController.protegerRota, pedidoController.exibirFaturamento);
app.post('/faturamento/fechar', pedidoController.protegerRota, pedidoController.fecharCaixa);
app.get('/simulador', pedidoController.protegerRota, pedidoController.telaSimulador);
app.post('/simulador/enviar', pedidoController.protegerRota, pedidoController.processarSimulacao);
app.get('/auditoria', pedidoController.protegerRota, pedidoController.exibirAuditoria);

// Rotas Protegidas - Gestão de Cardápio (NOVAS ROTAS)
app.get('/cardapio', pedidoController.protegerRota, cardapioController.listarCardapio);
app.get('/cardapio/novo', pedidoController.protegerRota, cardapioController.telaNovoProduto);
app.post('/cardapio/novo', pedidoController.protegerRota, cardapioController.upload, cardapioController.adicionarProduto);
app.post('/cardapio/toggle', pedidoController.protegerRota, cardapioController.alternarDisponibilidade);
app.post('/cardapio/excluir', pedidoController.protegerRota, cardapioController.excluirProduto);

app.listen(3000, () => {
    console.log('Sistema Delivery ativo com Cardápio em http://localhost:3000');
});
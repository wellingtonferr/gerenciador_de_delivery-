const express = require('express');
const session = require('express-session');
const app = express();
const pedidoController = require('./controllers/pedidoController');
const usuarioController = require('./controllers/usuarioController');

app.set('view engine', 'ejs');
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

// Rotas Protegidas
app.get('/', pedidoController.protegerRota, pedidoController.listarPainelCozinha);
app.post('/atualizar', pedidoController.protegerRota, pedidoController.atualizarStatus);
app.get('/pedido/detalhes/:id', pedidoController.protegerRota, pedidoController.verDetalhesPedido);
app.get('/faturamento', pedidoController.protegerRota, pedidoController.exibirFaturamento);
app.post('/faturamento/fechar', pedidoController.protegerRota, pedidoController.fecharCaixa);
app.get('/simulador', pedidoController.protegerRota, pedidoController.telaSimulador);
app.post('/simulador/enviar', pedidoController.protegerRota, pedidoController.processarSimulacao);
app.get('/auditoria', pedidoController.protegerRota, pedidoController.exibirAuditoria);

app.listen(3000, () => {
    console.log('Sistema Delivery ativo com Refinamentos em http://localhost:3000');
});
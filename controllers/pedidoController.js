const db = require('../config/db');

exports.protegerRota = (req, res, next) => {
    if (!req.session.usuarioLogado) {
        return res.redirect('/login');
    }
    next();
};

exports.listarPainelCozinha = async (req, res) => {
    try {
        const [pedidos] = await db.query('SELECT * FROM vw_painel_cozinha');
        res.render('dashboard', { pedidos, usuario: req.session.usuarioLogado });
    } catch (err) {
        res.status(500).send("Erro ao carregar painel: " + err.message);
    }
};

// PONTO 1: Buscar detalhes de um pedido específico
exports.verDetalhesPedido = async (req, res) => {
    try {
        const id = req.params.id;
        const [detalhes] = await db.query('SELECT * FROM vw_detalhes_pedido WHERE id_pedido = ?', [id]);
        const [itens] = await db.query(
            `SELECT ip.*, p.nome FROM Item_Pedido ip 
             JOIN Produto p ON ip.id_produto = p.id_produto 
             WHERE ip.id_pedido = ?`, [id]
        );
        
        if (detalhes.length > 0) {
            res.render('detalhe_pedido', { pedido: detalhes[0], itens });
        } else {
            res.status(404).send("Pedido não encontrado");
        }
    } catch (err) {
        res.status(500).send("Erro ao carregar detalhes: " + err.message);
    }
};

exports.atualizarStatus = async (req, res) => {
    try {
        const { id_pedido, status } = req.body;
        const id_usuario = req.session.usuarioLogado.id_usuario;
        await db.query('CALL sp_alterar_status_pedido(?, ?, ?)', [id_pedido, id_usuario, status]);
        res.redirect('/');
    } catch (err) {
        res.status(500).send("Erro ao atualizar: " + err.message);
    }
};

exports.exibirFaturamento = async (req, res) => {
    try {
        const [relatorio] = await db.query('SELECT * FROM vw_faturamento_plataforma');
        // Enviamos o fechamento como null por padrão, ele só aparece se clicar no botão
        res.render('faturamento', { relatorio, fechamento: null });
    } catch (err) {
        res.status(500).send("Erro ao carregar faturamento: " + err.message);
    }
};

// PONTO 2: Executa o Fechamento de Caixa Avançado
exports.fecharCaixa = async (req, res) => {
    try {
        const [relatorio] = await db.query('SELECT * FROM vw_faturamento_plataforma');
        
        // Consultas para o fechamento "bem fechadinho"
        const [totalGeral] = await db.query("SELECT COUNT(*) as qtd, SUM(valor_total) as bruto FROM Pedido WHERE status_atual = 'Entregue'");
        const [rankingProdutos] = await db.query("SELECT * FROM vw_ranking_produtos LIMIT 3");
        const [origemMaisPedidos] = await db.query("SELECT Plataforma FROM vw_faturamento_plataforma ORDER BY Total_Pedidos DESC LIMIT 1");

        const fechamento = {
            qtd_total: totalGeral[0].qtd || 0,
            faturamento_total: totalGeral[0].bruto || 0,
            produtos_top: rankingProdutos,
            melhor_plataforma: origemMaisPedidos.length > 0 ? origemMaisPedidos[0].Plataforma : 'Nenhuma'
        };

        res.render('faturamento', { relatorio, fechamento });
    } catch (err) {
        res.status(500).send("Erro ao fechar caixa: " + err.message);
    }
};

// PONTO 3: Telas para Simulação de Pedido
exports.telaSimulador = async (req, res) => {
    try {
        const [plataformas] = await db.query('SELECT * FROM Plataforma');
        const [clientes] = await db.query('SELECT * FROM Cliente');
        const [produtos] = await db.query('SELECT * FROM Produto');
        res.render('simulador', { plataformas, clientes, produtos });
    } catch (err) {
        res.status(500).send("Erro ao carregar simulador: " + err.message);
    }
};

exports.processarSimulacao = async (req, res) => {
    try {
        const { id_plataforma, id_cliente, id_produto, quantidade, tipo_pagamento } = req.body;
        
        // Regra dos botões: Se for "online", pago_online = true. Se for "entrega", pago_online = false.
        const pago_online = (tipo_pagamento === 'online') ? 1 : 0;
        const forma_pagamento = (tipo_pagamento === 'online') ? 'Pago no App' : 'Pagar na Entrega';

        await db.query('CALL sp_simular_pedido(?, ?, ?, ?, ?, ?)', [
            id_plataforma, id_cliente, id_produto, quantidade, forma_pagamento, pago_online
        ]);

        res.redirect('/');
    } catch (err) {
        res.status(500).send("Erro ao simular pedido: " + err.message);
    }
};

exports.exibirAuditoria = async (req, res) => {
    try {
        const [logs] = await db.query('SELECT * FROM Auditoria_Log ORDER BY data_hora DESC');
        res.render('auditoria', { logs });
    } catch (err) {
        res.status(500).send("Erro ao carregar auditoria: " + err.message);
    }
};
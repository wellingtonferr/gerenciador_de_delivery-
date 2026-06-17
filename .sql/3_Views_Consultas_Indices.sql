-- ========================================================
-- SCRIPT 3: VIEWS, ÍNDICES E CONSULTAS AVANÇADAS
-- ========================================================
USE centralizador_delivery;

-- --------------------------------------------------------
-- PARTE A: ÍNDICES (Otimização de Performance - EXPLAIN)
-- --------------------------------------------------------
-- Criando índices nas colunas mais buscadas para deixar o banco rápido
CREATE INDEX idx_pedido_status ON Pedido(status_atual);
CREATE INDEX idx_pedido_data ON Pedido(data_hora_criacao);
CREATE INDEX idx_cliente_telefone ON Cliente(telefone);

-- --------------------------------------------------------
-- PARTE B: VIEWS (Relatórios Gerenciais Salvos)
-- --------------------------------------------------------

-- VIEW 1: Resumo Financeiro por Plataforma (O cálculo de lucro)
-- Mostra quanto a loja vendeu, quanto pagou de taxa e o lucro líquido.
CREATE OR REPLACE VIEW vw_faturamento_plataforma AS
SELECT 
    pl.nome AS Plataforma,
    COUNT(pe.id_pedido) AS Total_Pedidos,
    SUM(pe.valor_total) AS Faturamento_Bruto,
    SUM(pe.valor_total * (pl.taxa_padrao / 100)) AS Total_Taxas,
    SUM(pe.valor_total - (pe.valor_total * (pl.taxa_padrao / 100))) AS Receita_Liquida
FROM Pedido pe
JOIN Plataforma pl ON pe.id_plataforma = pl.id_plataforma
WHERE pe.status_atual IN ('Entregue', 'Finalizado')
GROUP BY pl.nome;


-- VIEW 2: Relatório de Produtos Mais Vendidos (Ranking)
CREATE OR REPLACE VIEW vw_ranking_produtos AS
SELECT 
    pr.nome AS Produto,
    SUM(ip.quantidade) AS Quantidade_Vendida,
    SUM(ip.quantidade * ip.preco_unitario) AS Total_Arrecadado
FROM Item_Pedido ip
JOIN Pedido pe ON ip.id_pedido = pe.id_pedido
JOIN Produto pr ON ip.id_produto = pr.id_produto
WHERE pe.status_atual != 'Cancelado'
GROUP BY pr.nome
ORDER BY Quantidade_Vendida DESC;


-- VIEW 3: Painel da Cozinha (Pedidos Pendentes/Preparando com Detalhes)
CREATE OR REPLACE VIEW vw_painel_cozinha AS
SELECT 
    pe.id_pedido AS Numero_Pedido,
    pl.nome AS Origem,
    pe.status_atual AS Status,
    c.nome AS Cliente,
    DATE_FORMAT(pe.data_hora_criacao, '%H:%i') AS Hora_Pedido,
    GROUP_CONCAT(CONCAT(ip.quantidade, 'x ', pr.nome) SEPARATOR ', ') AS Itens_do_Pedido
FROM Pedido pe
JOIN Plataforma pl ON pe.id_plataforma = pl.id_plataforma
JOIN Cliente c ON pe.id_cliente = c.id_cliente
JOIN Item_Pedido ip ON pe.id_pedido = ip.id_pedido
JOIN Produto pr ON ip.id_produto = pr.id_produto
WHERE pe.status_atual IN ('Pendente', 'Preparando')
GROUP BY pe.id_pedido;

-- --------------------------------------------------------
-- PARTE C: CONSULTA AVANÇADA (Exemplo para o Professor)
-- --------------------------------------------------------
-- Para testar as Views criadas acima, basta rodar:
-- SELECT * FROM vw_faturamento_plataforma;
-- SELECT * FROM vw_ranking_produtos;
-- SELECT * FROM vw_painel_cozinha;
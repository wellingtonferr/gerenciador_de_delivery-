-- ========================================================
-- SCRIPT 4: PROCEDURES, TRIGGERS E TRANSAÇÕES
-- ========================================================
USE centralizador_delivery;

-- --------------------------------------------------------
-- 1. PROCEDURE: Alterar Status do Pedido (com Transação)
-- Protege o banco: garante que o histórico seja gravado junto com o update
-- --------------------------------------------------------
DELIMITER //
CREATE PROCEDURE sp_alterar_status_pedido(
    IN p_id_pedido INT,
    IN p_id_usuario INT,
    IN p_novo_status VARCHAR(50)
)
BEGIN
    DECLARE v_status_anterior VARCHAR(50);
    
    START TRANSACTION;
        -- Pega o status atual
        SELECT status_atual INTO v_status_anterior FROM Pedido WHERE id_pedido = p_id_pedido;
        
        -- Atualiza
        UPDATE Pedido SET status_atual = p_novo_status WHERE id_pedido = p_id_pedido;
        
        -- Registra no histórico
        INSERT INTO Historico_Status (id_pedido, id_usuario, status_anterior, status_novo)
        VALUES (p_id_pedido, p_id_usuario, v_status_anterior, p_novo_status);
    COMMIT;
END //
DELIMITER ;

-- --------------------------------------------------------
-- 2. TRIGGER: Auditoria Automática
-- Toda vez que deletarem um Produto ou Plataforma, o sistema loga quem foi
-- --------------------------------------------------------
DELIMITER //
CREATE TRIGGER trg_auditoria_delete
AFTER DELETE ON Produto
FOR EACH ROW
BEGIN
    INSERT INTO Auditoria_Log (tabela_afetada, acao, detalhes)
    VALUES ('Produto', 'DELETE', CONCAT('Produto removido: ', OLD.nome));
END //
DELIMITER ;

-- --------------------------------------------------------
-- 3. PROCEDURE: Fechamento de Caixa Simulado
-- Retorna o resumo do dia para o Gerente
-- --------------------------------------------------------
DELIMITER //
CREATE PROCEDURE sp_fechamento_caixa_diario()
BEGIN
    SELECT 
        DATE(data_hora_criacao) AS Data,
        COUNT(id_pedido) AS Pedidos_Totais,
        SUM(valor_total) AS Faturamento_Total
    FROM Pedido
    WHERE DATE(data_hora_criacao) = CURDATE()
    GROUP BY Data;
END //
DELIMITER ;
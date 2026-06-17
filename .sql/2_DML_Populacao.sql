-- ========================================================
-- SCRIPT 2: DML - INSERÇÃO DE DADOS (POPULAÇÃO DO BANCO)
-- ========================================================
USE centralizador_delivery;

-- Inserindo Plataformas
INSERT INTO Plataforma (nome, taxa_padrao, status_operacao) VALUES 
('iFood', 12.00, 'Aberto'),
('Rappi', 10.00, 'Aberto'),
('Site Próprio', 0.00, 'Aberto');

-- Inserindo Clientes
INSERT INTO Cliente (nome, telefone, endereco_entrega) VALUES 
('João Silva', '11999998888', 'Rua das Flores, 123 - Centro'),
('Maria Souza', '11977776666', 'Av. Paulista, 1000 - Apto 45'),
('Carlos Pereira', '11955554444', 'Rua Augusta, 500');

-- Inserindo Produtos
INSERT INTO Produto (nome, descricao, preco, ativo_global) VALUES 
('X-Tudo', 'Pão, hamburguer 160g, queijo, bacon, ovo, salada', 35.50, TRUE),
('X-Bacon', 'Pão, hamburguer 160g, queijo, muito bacon', 28.90, TRUE),
('Coca-Cola 2L', 'Refrigerante gelado', 12.00, TRUE),
('Batata Frita', 'Porção de 400g', 18.00, TRUE);

-- Associando Produtos às Plataformas
INSERT INTO Produto_Plataforma (id_produto, id_plataforma, ativo_na_plataforma) VALUES 
(1, 1, TRUE), (1, 2, TRUE), (1, 3, TRUE), -- X-Tudo em todos
(2, 1, TRUE), (2, 3, TRUE),               -- X-Bacon só no iFood e Site (Rappi=False)
(3, 1, TRUE), (3, 2, TRUE), (3, 3, TRUE); -- Coca em todos

-- Inserindo Perfis e Usuários
INSERT INTO Perfil_Acesso (nome_perfil) VALUES ('Gerente'), ('Chapeiro'), ('Atendente');

INSERT INTO Usuario (id_perfil, nome, email, senha_hash) VALUES 
(1, 'Admin Supremo', 'admin@loja.com', 'hash_senha_123'),
(2, 'Zé da Chapa', 'chapa@loja.com', 'hash_senha_456');

-- Inserindo Pedidos Simples
INSERT INTO Pedido (id_plataforma, id_cliente, valor_total, status_atual, forma_pagamento, pago_online) VALUES 
(1, 1, 47.50, 'Entregue', 'Pix iFood', TRUE),
(2, 2, 28.90, 'Preparando', 'Cartão Rappi', TRUE),
(3, 3, 53.50, 'Pendente', 'Dinheiro', FALSE);

-- Inserindo Itens dos Pedidos
INSERT INTO Item_Pedido (id_pedido, id_produto, quantidade, preco_unitario) VALUES 
(1, 1, 1, 35.50), (1, 3, 1, 12.00), -- Pedido 1: X-Tudo e Coca
(2, 2, 1, 28.90),                   -- Pedido 2: X-Bacon
(3, 1, 1, 35.50), (3, 4, 1, 18.00); -- Pedido 3: X-Tudo e Batata Frita
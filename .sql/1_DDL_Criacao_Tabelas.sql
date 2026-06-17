-- ========================================================
-- SCRIPT 1: DDL - CRIAÇÃO DO BANCO DE DADOS E TABELAS
-- ========================================================

CREATE DATABASE IF NOT EXISTS centralizador_delivery;
USE centralizador_delivery;

-- 1. TABELAS INDEPENDENTES (PAIS)
CREATE TABLE Plataforma (
    id_plataforma INT PRIMARY KEY AUTO_INCREMENT,
    nome VARCHAR(50) NOT NULL,
    taxa_padrao DECIMAL(5,2) NOT NULL,
    status_operacao VARCHAR(20) NOT NULL DEFAULT 'Aberto'
);

CREATE TABLE Cliente (
    id_cliente INT PRIMARY KEY AUTO_INCREMENT,
    nome VARCHAR(100) NOT NULL,
    telefone VARCHAR(20) NOT NULL,
    endereco_entrega TEXT NOT NULL
);

CREATE TABLE Produto (
    id_produto INT PRIMARY KEY AUTO_INCREMENT,
    nome VARCHAR(100) NOT NULL,
    descricao TEXT,
    preco DECIMAL(10,2) NOT NULL,
    ativo_global BOOLEAN NOT NULL DEFAULT TRUE
);

CREATE TABLE Perfil_Acesso (
    id_perfil INT PRIMARY KEY AUTO_INCREMENT,
    nome_perfil VARCHAR(50) NOT NULL
);

-- 2. TABELAS DE LIGAÇÃO E DEPENDENTES NÍVEL 1
CREATE TABLE Produto_Plataforma (
    id_produto INT,
    id_plataforma INT,
    ativo_na_plataforma BOOLEAN NOT NULL DEFAULT TRUE,
    PRIMARY KEY (id_produto, id_plataforma),
    FOREIGN KEY (id_produto) REFERENCES Produto(id_produto) ON DELETE CASCADE,
    FOREIGN KEY (id_plataforma) REFERENCES Plataforma(id_plataforma) ON DELETE CASCADE
);

CREATE TABLE Usuario (
    id_usuario INT PRIMARY KEY AUTO_INCREMENT,
    id_perfil INT NOT NULL,
    nome VARCHAR(100) NOT NULL,
    email VARCHAR(100) NOT NULL UNIQUE,
    senha_hash VARCHAR(255) NOT NULL,
    FOREIGN KEY (id_perfil) REFERENCES Perfil_Acesso(id_perfil)
);

-- 3. O CORAÇÃO DO SISTEMA
CREATE TABLE Pedido (
    id_pedido INT PRIMARY KEY AUTO_INCREMENT,
    id_plataforma INT NOT NULL,
    id_cliente INT NOT NULL,
    valor_total DECIMAL(10,2) NOT NULL,
    status_atual VARCHAR(50) NOT NULL DEFAULT 'Pendente',
    data_hora_criacao DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    forma_pagamento VARCHAR(50),
    pago_online BOOLEAN NOT NULL DEFAULT FALSE,
    FOREIGN KEY (id_plataforma) REFERENCES Plataforma(id_plataforma),
    FOREIGN KEY (id_cliente) REFERENCES Cliente(id_cliente)
);

-- 4. TABELAS DEPENDENTES NÍVEL 2 (FILHOS DO PEDIDO)
CREATE TABLE Item_Pedido (
    id_pedido INT,
    id_produto INT,
    quantidade INT NOT NULL,
    preco_unitario DECIMAL(10,2) NOT NULL,
    PRIMARY KEY (id_pedido, id_produto),
    FOREIGN KEY (id_pedido) REFERENCES Pedido(id_pedido) ON DELETE CASCADE,
    FOREIGN KEY (id_produto) REFERENCES Produto(id_produto)
);

CREATE TABLE Historico_Status (
    id_historico INT PRIMARY KEY AUTO_INCREMENT,
    id_pedido INT NOT NULL,
    id_usuario INT, -- Pode ser NULL se a alteração for automática via sistema
    status_anterior VARCHAR(50),
    status_novo VARCHAR(50) NOT NULL,
    data_mudanca DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (id_pedido) REFERENCES Pedido(id_pedido) ON DELETE CASCADE,
    FOREIGN KEY (id_usuario) REFERENCES Usuario(id_usuario)
);

-- 5. TABELA DE AUDITORIA GERAL
CREATE TABLE Auditoria_Log (
    id_log INT PRIMARY KEY AUTO_INCREMENT,
    tabela_afetada VARCHAR(50) NOT NULL,
    acao VARCHAR(50) NOT NULL,
    id_usuario_responsavel INT,
    data_hora DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    detalhes TEXT,
    FOREIGN KEY (id_usuario_responsavel) REFERENCES Usuario(id_usuario) ON DELETE SET NULL
);
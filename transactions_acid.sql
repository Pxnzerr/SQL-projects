-- ==========================================================
-- GUIA PRÁTICO: TRANSAÇÕES, PROPRIEDADES ACID E CONTROLE DE FLUXO
-- ==========================================================

-- 1. Criação de tabelas de contas bancárias para simulação de transferências
DROP TABLE IF EXISTS historico_transferencias;
DROP TABLE IF EXISTS contas_bancarias;

CREATE TABLE contas_bancarias (
    id_conta INT AUTO_INCREMENT PRIMARY KEY,
    titular VARCHAR(100) NOT NULL,
    saldo DECIMAL(12, 2) NOT NULL CHECK (saldo >= 0)
);

CREATE TABLE historico_transferencias (
    id_transacao INT AUTO_INCREMENT PRIMARY KEY,
    id_origem INT NOT NULL,
    id_destino INT NOT NULL,
    valor DECIMAL(12, 2) NOT NULL,
    data_transacao TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Inserção de saldos iniciais
INSERT INTO contas_bancarias (titular, saldo) VALUES
('Ana Silva', 1000.00),
('Carlos Souza', 500.00);

-- 2. Transação Atômica com Controle de Erro e SAVEPOINT
START TRANSACTION;

-- Débito na conta origem
UPDATE contas_bancarias
SET saldo = saldo - 200.00
WHERE id_conta = 1;

-- Criando um ponto de restauração
SAVEPOINT antes_do_credito;

-- Crédito na conta destino
UPDATE contas_bancarias
SET saldo = saldo + 200.00
WHERE id_conta = 2;

-- Registro do log
INSERT INTO historico_transferencias (id_origem, id_destino, valor)
VALUES (1, 2, 200.00);

-- Se tudo ocorreu com sucesso, confirmação da transação
COMMIT;

-- 3. Exemplo de Rollback manual em caso de falha:
-- START TRANSACTION;
-- UPDATE contas_bancarias SET saldo = saldo - 10000.00 WHERE id_conta = 1; -- falha na constraint
-- ROLLBACK;

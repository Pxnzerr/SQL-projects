-- ==========================================================
-- GUIA PRÁTICO: INDEXAÇÃO E OTIMIZAÇÃO DE CONSULTAS EM SQL
-- ==========================================================

-- 1. Criação de tabela de clientes e pedidos para teste de performance
DROP TABLE IF EXISTS pedidos_otimizacao;
DROP TABLE IF EXISTS clientes_otimizacao;

CREATE TABLE clientes_otimizacao (
    id_cliente INT AUTO_INCREMENT PRIMARY KEY,
    nome VARCHAR(100) NOT NULL,
    email VARCHAR(100) NOT NULL UNIQUE,
    cidade VARCHAR(50),
    estado CHAR(2),
    data_criacao TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE pedidos_otimizacao (
    id_pedido INT AUTO_INCREMENT PRIMARY KEY,
    id_cliente INT NOT NULL,
    valor_total DECIMAL(10, 2) NOT NULL,
    status_pedido VARCHAR(20) NOT NULL,
    data_pedido DATETIME NOT NULL,
    CONSTRAINT fk_pedidos_clientes FOREIGN KEY (id_cliente) REFERENCES clientes_otimizacao(id_cliente)
);

-- 2. Criação de Índices Estratégicos
-- Índice simples para buscas por cidade e estado
CREATE INDEX idx_clientes_cidade_estado ON clientes_otimizacao(estado, cidade);

-- Índice composto para filtragem de pedidos por status e data
CREATE INDEX idx_pedidos_status_data ON pedidos_otimizacao(status_pedido, data_pedido);

-- 3. Análise de Plano de Execução (EXPLAIN / EXPLAIN ANALYZE)
-- Consulta utilizando os índices criados
EXPLAIN
SELECT 
    c.nome,
    c.cidade,
    p.id_pedido,
    p.valor_total,
    p.data_pedido
FROM clientes_otimizacao c
JOIN pedidos_otimizacao p ON c.id_cliente = p.id_cliente
WHERE c.estado = 'SP'
  AND p.status_pedido = 'ENTREGUE'
  AND p.data_pedido >= '2026-01-01';

-- 4. Boas Práticas de Otimização:
-- - Evitar SELECT * em produção
-- - Usar índices compostos respeitando a ordem das colunas no WHERE/JOIN
-- - Evitar aplicar funções em colunas indexadas no WHERE (ex: WHERE YEAR(data_pedido) = 2026 impede uso do índice)

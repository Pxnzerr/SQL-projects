-- ==========================================================
-- GUIA PRÁTICO: VIEWS, PROCEDURES E FUNCTIONS EM SQL
-- ==========================================================

-- 1. Criação de View Materializada/Lógica para Relatórios
CREATE OR REPLACE VIEW vw_resumo_vendas AS
SELECT 
    departamento,
    COUNT(id_venda) AS total_vendas_realizadas,
    SUM(valor_venda) AS faturamento_total,
    ROUND(AVG(valor_venda), 2) AS ticket_medio,
    MAX(valor_venda) AS maior_venda
FROM vendas_estudo
GROUP BY departamento;

-- Consulta rápida utilizando a View
SELECT * FROM vw_resumo_vendas;

-- 2. Criação de Stored Procedure com Parâmetros de Entrada e Saída
DELIMITER $$

DROP PROCEDURE IF EXISTS sp_calcular_comissao $$
CREATE PROCEDURE sp_calcular_comissao(
    IN p_vendedor VARCHAR(50),
    IN p_percentual_comissao DECIMAL(5, 2),
    OUT p_total_comissao DECIMAL(10, 2)
)
BEGIN
    DECLARE v_total_vendas DECIMAL(10, 2) DEFAULT 0;

    SELECT COALESCE(SUM(valor_venda), 0)
    INTO v_total_vendas
    FROM vendas_estudo
    WHERE vendedor = p_vendedor;

    SET p_total_comissao = (v_total_vendas * p_percentual_comissao) / 100;
END $$

DELIMITER ;

-- 3. Execução da Stored Procedure
CALL sp_calcular_comissao('Alice', 5.0, @comissao_alice);
SELECT @comissao_alice AS comissao_total;

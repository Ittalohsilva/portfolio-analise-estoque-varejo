-- =====================================================================
-- PROJETO: Inteligência de Estoque e Análise de Perdas - Recife Farma
-- AUTOR: Ittalo Henrique da Silva
-- OBJETIVO: Queries para auditoria de inventário e giro de estoque
-- =====================================================================

-- QUERY 1: Análise de Produtos Sem Giro (Estoque Parado)
-- Identifica itens com mais de 50 unidades paradas sem nenhuma venda recente
SELECT 
    p.id_produto,
    p.nome_produto,
    p.categoria,
    e.quantidade_atual,
    e.data_ultima_entrada
FROM produtos p
INNER JOIN estoque e ON p.id_produto = e.id_produto
LEFT JOIN vendas v ON p.id_produto = v.id_produto
WHERE e.quantidade_atual > 50 
  AND v.id_produto IS NULL
ORDER BY e.quantidade_atual DESC;


-- QUERY 2: Cálculo de Curva ABC por Faturamento
-- Agrupa as vendas por categoria para entender quais produtos geram mais receita
SELECT 
    p.categoria,
    SUM(v.quantidade_vendida) AS total_unidades_vendidas,
    SUM(v.quantidade_vendida * p.preco_custo * 1.3) AS faturamento_estimado
FROM vendas v
INNER JOIN produtos p ON v.id_produto = p.id_produto
GROUP BY p.categoria
ORDER BY faturamento_estimado DESC;


-- QUERY 3: Auditoria de Validade e Risco de Quebra Comercial
-- Cruza dados de produtos com estoque alto que precisam de ações promocionais imediatas
SELECT 
    p.nome_produto,
    p.categoria,
    e.quantidade_atual,
    CASE 
        WHEN e.quantidade_atual > 200 THEN 'Risco Alto de Perda por Vencimento'
        WHEN e.quantidade_atual BETWEEN 100 AND 200 THEN 'Atenção - Ajustar Reposição'
        ELSE 'Estoque Saudável'
    END AS status_auditoria
FROM estoque e
INNER JOIN produtos p ON e.id_produto = p.id_produto
ORDER BY e.quantidade_atual DESC;

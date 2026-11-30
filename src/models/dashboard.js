var database = require("../database/config");

// Busca os indicadores e listas usados pelos gráficos da dashboard.

// Conta quantos usuários estão cadastrados.
function buscarTotalUsuarios() {
    var instrucaoSql = `
        SELECT COUNT(*) AS total_usuarios
        FROM usuario;
    `;
    return database.executar(instrucaoSql);
}

// Calcula a idade média dos usuários, com uma casa decimal.
function buscarMediaIdadeUsuarios() {
    var instrucaoSql = `
        SELECT ROUND(AVG(TIMESTAMPDIFF(YEAR, data_nascimento, CURDATE())), 1) AS media_idade
        FROM usuario;
    `;
    return database.executar(instrucaoSql);
}

// Agrupa os usuários pela idade atual.
function buscarUsuariosPorIdade() {
    var instrucaoSql = `
        SELECT TIMESTAMPDIFF(YEAR, data_nascimento, CURDATE()) AS idade, COUNT(*) AS total
        FROM usuario
        GROUP BY idade
        ORDER BY idade ASC;
    `;
    return database.executar(instrucaoSql);
}

// Agrupa os usuários nas faixas de idade exibidas pela dashboard.
function buscarUsuariosPorFaixaIdade() {
    var instrucaoSql = `
        SELECT
            CASE
                WHEN TIMESTAMPDIFF(YEAR, data_nascimento, CURDATE()) <= 12 THEN 'ATÉ 12 ANOS'
                WHEN TIMESTAMPDIFF(YEAR, data_nascimento, CURDATE()) <= 17 THEN '13 A 17 ANOS'
                WHEN TIMESTAMPDIFF(YEAR, data_nascimento, CURDATE()) <= 24 THEN '18 A 24 ANOS'
                WHEN TIMESTAMPDIFF(YEAR, data_nascimento, CURDATE()) <= 34 THEN '25 A 34 ANOS'
                WHEN TIMESTAMPDIFF(YEAR, data_nascimento, CURDATE()) <= 44 THEN '35 A 44 ANOS'
                WHEN TIMESTAMPDIFF(YEAR, data_nascimento, CURDATE()) <= 59 THEN '45 A 59 ANOS'
                ELSE '60 ANOS OU MAIS'
            END AS faixa_idade,
            COUNT(*) AS total
        FROM usuario
        WHERE data_nascimento IS NOT NULL
        GROUP BY 1
        ORDER BY MIN(TIMESTAMPDIFF(YEAR, data_nascimento, CURDATE()));
    `;
    return database.executar(instrucaoSql);
}

// Agrupa os cadastros por dia.
function buscarUsuariosPorData() {
    var instrucaoSql = `
        SELECT DATE_FORMAT(data_cadastro, '%d/%m/%Y') AS data_cadastro, COUNT(*) AS total
        FROM usuario
        GROUP BY DATE(data_cadastro), DATE_FORMAT(data_cadastro, '%d/%m/%Y')
        ORDER BY DATE(data_cadastro) ASC;
    `;
    return database.executar(instrucaoSql);
}

// Conta as avaliações pela experiência escolhida pelos usuários.
function buscarAvaliacoesPorExperiencia() {
    var instrucaoSql = `
        SELECT experiencia, COUNT(*) AS total
        FROM avaliacao
        GROUP BY experiencia
        ORDER BY CASE experiencia
            WHEN 'Excelente' THEN 1
            WHEN 'Boa' THEN 2
            WHEN 'Regular' THEN 3
            WHEN 'Ruim' THEN 4
        END;
    `;
    return database.executar(instrucaoSql);
}

// Conta as escolhas de cada titã registradas nas avaliações.
function buscarTitansMaisEscolhidos() {
    var instrucaoSql = `
        SELECT titan.nome, COUNT(*) AS total
        FROM avaliacao_titan
        JOIN titan
            ON avaliacao_titan.fk_titan = titan.id_titan
        GROUP BY titan.id_titan, titan.nome
        ORDER BY total DESC, titan.nome ASC;
    `;
    return database.executar(instrucaoSql);
}

// Conta quantas avaliações escolheram cada fase.
function buscarFasesMaisEscolhidas() {
    var instrucaoSql = `
        SELECT fase.nome, COUNT(*) AS total
        FROM avaliacao
        INNER JOIN fase
            ON avaliacao.fk_fase = fase.id_fase
        GROUP BY fase.id_fase, fase.nome
        ORDER BY total DESC, fase.nome ASC;
    `;
    return database.executar(instrucaoSql);
}

module.exports = {
    buscarTotalUsuarios,
    buscarMediaIdadeUsuarios,
    buscarUsuariosPorIdade,
    buscarUsuariosPorFaixaIdade,
    buscarUsuariosPorData,
    buscarAvaliacoesPorExperiencia,
    buscarTitansMaisEscolhidos,
    buscarFasesMaisEscolhidas
};
drop database projeto_reset;
CREATE DATABASE Projeto_reset;
USE Projeto_reset;

CREATE TABLE usuario (
    id_usuario INT PRIMARY KEY AUTO_INCREMENT,
    nome VARCHAR(100) NOT NULL,
    email VARCHAR(100) NOT NULL UNIQUE,
    senha VARCHAR(255) NOT NULL,
    data_nascimento DATE NOT NULL,
    data_cadastro DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE fase (
    id_fase INT PRIMARY KEY AUTO_INCREMENT,
    nome VARCHAR(60) NOT NULL UNIQUE
);

-- Antes era "personagem". Agora a tabela guarda os titãs.
CREATE TABLE titan (
    id_titan INT PRIMARY KEY AUTO_INCREMENT,
    nome VARCHAR(45) NOT NULL UNIQUE
);

CREATE TABLE avaliacao (
    id_avaliacao INT PRIMARY KEY AUTO_INCREMENT,
    experiencia VARCHAR(10) NOT NULL CHECK (experiencia IN ('Excelente', 'Boa', 'Regular', 'Ruim')),
    por_que_fase VARCHAR(1000) NOT NULL,
    comentario VARCHAR(1000),
    data_hora DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    fk_usuario INT NOT NULL,
    fk_fase INT NOT NULL,
    CONSTRAINT ch_fk_usuario FOREIGN KEY (fk_usuario) REFERENCES usuario(id_usuario),
    CONSTRAINT ch_fk_fase FOREIGN KEY (fk_fase) REFERENCES fase(id_fase)
);

-- Antes era "avaliacao_personagem". Liga cada avaliação aos titãs escolhidos.
CREATE TABLE avaliacao_titan (
    fk_avaliacao INT NOT NULL,
    fk_titan INT NOT NULL,
    PRIMARY KEY (fk_avaliacao, fk_titan),
    CONSTRAINT ch_fk_avaliacao_titan FOREIGN KEY (fk_avaliacao) REFERENCES avaliacao(id_avaliacao),
    CONSTRAINT ch_fk_titan FOREIGN KEY (fk_titan) REFERENCES titan(id_titan)
);

INSERT INTO usuario (nome, email, senha, data_nascimento) VALUES
    ('Victor Mansur', 'victor@email.com', 'senha_de_teste', '2007-03-15'),
    ('Ana Souza', 'ana@email.com', 'senha_de_teste', '2003-08-10');

INSERT INTO fase (nome) VALUES
    ('Wumpa Island'),
    ('Lumber Yard'),
    ('N. Sanity Island'),
    ('Uka Tree'),
    ('Cortex''s Lair / Doominator');

INSERT INTO titan (nome) VALUES
    ('Goar'),
    ('Magmadon'),
    ('Stench'),
    ('Snipe'),
    ('Spilo'),
    ('Es-Electric'),
    ('Shelophante'),
    ('Scorporilla'),
    ('Sludge'),
    ('Rattler'),
    ('Rhinoroller'),
    ('Yukitopus'),
    ('Uka Uka'),
    ('Arachnina');

-- Dados de teste
INSERT INTO avaliacao (experiencia, por_que_fase, comentario, fk_usuario, fk_fase) VALUES
    ('Excelente', 'A trilha e o visual da selva são muito marcantes.', NULL, 1, 1),
    ('Boa', 'Os desafios da serraria são divertidos.', 'Ótimo projeto!', 2, 2);

INSERT INTO avaliacao_titan (fk_avaliacao, fk_titan) VALUES
    (1, 1),
    (1, 2),
    (2, 1),
    (2, 4);

SELECT id_usuario, nome, email, (senha = 'senha_de_teste') AS senha_valida
FROM usuario WHERE email = 'ana@email.com';

SELECT id_usuario FROM usuario WHERE id_usuario = 1;

SELECT id_fase FROM fase WHERE nome = 'Wumpa Island';

SELECT id_titan, nome FROM titan WHERE nome IN ('Goar', 'Magmadon');

-- Dashboard model: conta quantos usuários estão cadastrados.
SELECT COUNT(*) AS total_usuarios
FROM usuario;

-- Dashboard model: calcula a idade média dos usuários cadastrados.
SELECT ROUND(AVG(TIMESTAMPDIFF(YEAR, data_nascimento, CURDATE())), 1) AS media_idade
FROM usuario;

-- Dashboard model: agrupa os usuários pela idade atual.
SELECT TIMESTAMPDIFF(YEAR, data_nascimento, CURDATE()) AS idade, COUNT(*) AS total
FROM usuario
GROUP BY idade
ORDER BY idade ASC;

-- Dashboard model: agrupa os usuários nas faixas de idade exibidas pela dashboard.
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

-- Dashboard model: agrupa os cadastros por dia.
SELECT DATE_FORMAT(data_cadastro, '%d/%m/%Y') AS data_cadastro, COUNT(*) AS total
FROM usuario
GROUP BY DATE(data_cadastro), DATE_FORMAT(data_cadastro, '%d/%m/%Y')
ORDER BY DATE(data_cadastro) ASC;

-- Dashboard model: conta as avaliações pela experiência escolhida.
SELECT experiencia, COUNT(*) AS total
FROM avaliacao
GROUP BY experiencia
ORDER BY CASE experiencia
    WHEN 'Excelente' THEN 1
    WHEN 'Boa' THEN 2
    WHEN 'Regular' THEN 3
    WHEN 'Ruim' THEN 4
END;

-- Dashboard model: conta quantas vezes cada titã foi escolhido nas avaliações.
SELECT titan.nome, COUNT(*) AS total
FROM avaliacao_titan
INNER JOIN titan
    ON avaliacao_titan.fk_titan = titan.id_titan
GROUP BY titan.id_titan, titan.nome
ORDER BY total DESC, titan.nome ASC;

-- Dashboard model: conta quantas avaliações escolheram cada fase.
SELECT fase.nome, COUNT(*) AS total
FROM avaliacao
INNER JOIN fase
    ON avaliacao.fk_fase = fase.id_fase
GROUP BY fase.id_fase, fase.nome
ORDER BY total DESC, fase.nome ASC;
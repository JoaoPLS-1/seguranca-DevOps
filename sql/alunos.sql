CREATE TABLE IF NOT EXISTS alunos (
    id INTEGER PRIMARY KEY,
    nome TEXT NOT NULL,
    curso TEXT NOT NULL
);
INSERT INTO alunos (id, nome, curso)
VALUES (1, 'Joao', 'Seguranca em Infraestrutura e Desenvolvimento Agil')
ON CONFLICT (id) DO NOTHING;
SELECT id, nome, curso FROM alunos ORDER BY id;

USE Biblioteca_5by5;


GO
--AUTORES
INSERT  INTO Autor (
    Nome,
    Nacionalidade
)
VALUES             ('Robert C. Martin', 'Americana'),
                   ('Martin Fowler', 'Britânica'),
                   ('Andrew Hunt', 'Americana'),
                   ('David Thomas', 'Canadense'),
                   ('Eric Evans', 'Americana');

--LIVROS
INSERT  INTO Livro (
    ISBN,
    Titulo,
    Editora,
    Ano_Publicacao,
    Quantidade_Disponivel
)
VALUES             ('9780000000001', 'Código Limpo', 'Alta Books', 2009, 3),
                   ('9780000000002', 'Refatoração', 'Novatec', 2019, 2),
                   ('9780000000003', 'O Programador Pragmático', 'Bookman', 2020, 5),
                   ('9780000000004', 'Domain-Driven Design', 'Alta Books', 2016, 0),
                   ('9780000000005', 'Arquitetura Limpa', 'Alta Books', 2019, 1);

-- AUTOR_LIVRO
INSERT  INTO Autor_Livro (
    ISBN,
    ID_Autor
)
VALUES                   ('9780000000001', 2),
                         ('9780000000001', 1),
                         ('9780000000002', 2),
                         ('9780000000003', 3),
                         ('9780000000003', 4),
                         ('9780000000004', 5),
                         ('9780000000005', 1);

-- ALUNOS
INSERT  INTO Aluno (
    Nome,
    Email,
    Telefone
)
VALUES             ('Ana Silva', 'ana@5by5.com.br', '16999990001'),
                   ('Bruno Santos', 'bruno@5by5.com.br', '16999990002'),
                   ('Carla Oliveira', 'carla@5by5.com.br', NULL),
                   ('Diego Souza', 'diego@5by5.com.br', '16999990004'),
                   ('Eduardo Lima', 'eduardo@5by5.com.br', '16999990005');

SELECT l.ISBN,
       l.Titulo,
       l.Editora,
       l.Ano_Publicacao,
       l.Quantidade_Disponivel,
       a.nome AS Nome_Autor,
       a.nacionalidade AS Nacionalidade_Autor
FROM   LIVRO AS l
       INNER JOIN
       AUTOR_LIVRO AS al
       ON l.ISBN = al.ISBN
       INNER JOIN
       AUTOR AS a
       ON a.ID_Autor = al.ID_Autor;

-- ADICIONANDO EMPRESTIMOS 
SELECT *
FROM   ALUNO;

EXECUTE SP_Realiza_Emprestimo @pISBN = '9780000000001', @pID_Aluno = 2;

EXECUTE SP_Realiza_Emprestimo @pISBN = '9780000000003', @pID_Aluno = 3;

SELECT *
FROM   emprestimo;

SELECT *
FROM   Livro;

--- SIMULANDO ATRASO
UPDATE Emprestimo
SET    Data_Emprestimo = DATEADD (
                             DAY,
                             -10,
                             GETDATE()
                         )
WHERE  ID_Aluno = 3
       AND ISBN = '9780000000003'
       AND Situacao = 'Ativo';

EXECUTE SP_Atualiza_Atrasos ;

-- REALIZANDO DEVOLUÇÃO
EXECUTE SP_Realiza_Emprestimo @pISBN = '9780000000001', @pID_Aluno = 3;

EXECUTE SP_Realiza_Devolucao @pID_Emprestimo = 2;

SELECT *
FROM   Emprestimo;

SELECT *
FROM   Livro;
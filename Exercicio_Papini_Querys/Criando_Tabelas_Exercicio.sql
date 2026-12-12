
CREATE DATABASE Biblioteca_5by5;


GO
USE Biblioteca_5by5;


GO
CREATE TABLE Autor (
    ID_Autor      INT           IDENTITY (1, 1),
    Nacionalidade VARCHAR (20) ,
    Nome          VARCHAR (100) NOT NULL,
    CONSTRAINT PK_autor PRIMARY KEY CLUSTERED (ID_Autor)
);

CREATE TABLE Livro (
    ISBN                  VARCHAR (13) ,
    Titulo                VARCHAR (100) NOT NULL,
    Editora               VARCHAR (100),
    Ano_Publicacao        INT          ,
    Quantidade_Disponivel INT           NOT NULL,
    CONSTRAINT PK_livro PRIMARY KEY CLUSTERED (ISBN),
    CONSTRAINT CK_Quantidade CHECK (Quantidade_Disponivel >= 0)
);

CREATE TABLE Autor_Livro (
    ISBN     VARCHAR (13),
    ID_Autor INT         ,
    CONSTRAINT PK_Autor_Livro PRIMARY KEY CLUSTERED (ISBN, ID_Autor),
    CONSTRAINT FK_Autor_Livro_Livro FOREIGN KEY (ISBN) REFERENCES Livro (ISBN),
    CONSTRAINT FK_Autor_Livro_Autor FOREIGN KEY (ID_Autor) REFERENCES Autor (ID_Autor)
);

CREATE TABLE Aluno (
    ID_Aluno      INT           IDENTITY (1, 1),
    Nome          VARCHAR (100) NOT NULL,
    Email         VARCHAR (100) NOT NULL,
    Telefone      VARCHAR (11) ,
    Data_Cadastro DATE          DEFAULT CAST (GETDATE() AS DATE) NOT NULL,
    CONSTRAINT CK_Email CHECK (Email LIKE '%5by5.com.br'),
    CONSTRAINT PK_Aluno PRIMARY KEY CLUSTERED (ID_Aluno)
);

CREATE TABLE Emprestimo (
    ID_Emprestimo       INT          IDENTITY (1, 1),
    ISBN                VARCHAR (13) NOT NULL,
    ID_Aluno            INT          NOT NULL,
    Data_Emprestimo     DATE         DEFAULT CAST (GETDATE() AS DATE) NOT NULL,
    Data_Devolucao      DATE        ,
    Situacao            VARCHAR (10) DEFAULT 'Ativo' NOT NULL,
    Data_Prev_Devolucao AS           DATEADD(DAY, 7, Data_Emprestimo),
    CONSTRAINT PK_Emprestimo PRIMARY KEY CLUSTERED (ID_Emprestimo),
    CONSTRAINT FK_Emprestimo_Livro FOREIGN KEY (ISBN) REFERENCES Livro (ISBN),
    CONSTRAINT FK_Emprestimo_Aluno FOREIGN KEY (ID_Aluno) REFERENCES Aluno (ID_Aluno),
    CONSTRAINT CK_Situacao CHECK (Situacao = 'Ativo'
                                  OR Situacao = 'Devolvido'
                                  OR Situacao = 'Atrasado')
);
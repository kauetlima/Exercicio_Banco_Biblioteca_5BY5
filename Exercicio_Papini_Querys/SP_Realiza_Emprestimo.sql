CREATE OR ALTER PROCEDURE SP_Realiza_Emprestimo
    @pISBN VARCHAR (13),
    @pID_Aluno INT
AS
BEGIN
    SET NOCOUNT ON;
    IF @pISBN IS NULL
       OR @pID_Aluno IS NULL
        BEGIN
            RAISERROR ('Os parâmetros @pISBN e @pID_Aluno são obrigatórios.', 16, 1);
            RETURN;
        END
    IF NOT EXISTS (SELECT 1
                   FROM   Aluno
                   WHERE  ID_Aluno = @pID_Aluno)
        BEGIN
            RAISERROR ('Aluno não cadastrado no sistema.', 16, 1);
            RETURN;
        END
    IF NOT EXISTS (SELECT 1
                   FROM   Livro
                   WHERE  ISBN = @pISBN)
        BEGIN
            RAISERROR ('Livro não cadastrado no sistema.', 16, 1);
            RETURN;
        END
    DECLARE @Qtd_Disponivel AS INT;
    DECLARE @Situacao_Atrasada AS INT;
    DECLARE @Contador_Emprestimo AS INT;
    SELECT @Qtd_Disponivel = Quantidade_Disponivel
    FROM   Livro
    WHERE  ISBN = @pISBN;
    EXECUTE SP_Atualiza_Atrasos ;
    SELECT @Situacao_Atrasada = COUNT(*)
    FROM   Emprestimo
    WHERE  Situacao = 'Atrasado'
           AND ID_Aluno = @pID_Aluno;
    SELECT @Contador_Emprestimo = COUNT(*)
    FROM   Emprestimo
    WHERE  ID_Aluno = @pID_Aluno
           AND ISBN = @pISBN
           AND Situacao = 'Ativo';
    IF @Contador_Emprestimo > 0
        BEGIN
            PRINT 'O usuário já possui um exemplar desse livro.';
            RETURN;
        END
    ELSE
        IF @Situacao_Atrasada > 0
            BEGIN
                PRINT 'O estudante não pode realizar empréstimos.';
                RETURN;
            END
        ELSE
            IF @Qtd_Disponivel > 0 -- ESSE BEGIN TRANSCTION FOI UTILIZADO CHAT GPT PARA AJUDAR A ENTENDER E REALIZAR O COMANDO
                BEGIN
                    BEGIN TRY
                        -- Bloco TRY: tenta executar as operações, caso ocorra um erro de execução,o SQL Server direciona a execução para o CATCH.
                        BEGIN TRANSACTION; -- Inicia uma transação para garantir que o UPDATE e o INSERT sejam confirmados ou desfeitos juntos.
                        SET @Qtd_Disponivel -= 1;
                        UPDATE Livro
                        SET    Quantidade_Disponivel = @Qtd_Disponivel
                        WHERE  ISBN = @pISBN;
                        INSERT  INTO Emprestimo (
                            ISBN,
                            ID_Aluno
                        )
                        VALUES                  (@pISBN, @pID_Aluno);
                        COMMIT TRANSACTION; -- Confirma as alterações realizadas na transação após a execução bem-sucedida das operações.
                        PRINT 'Empréstimo realizado com sucesso.'; -- Informa o sucesso somente após o COMMIT.
                    END TRY
                    BEGIN CATCH
                        -- Bloco CATCH: trata os erros capturados durante o TRY.
                        IF @@TRANCOUNT > 0 --@@TRANCOUNT informa a quantidade de transações abertas na conexão atual.
                            BEGIN
                                PRINT 'Ocorreu um erro ao realizar o empréstimo.';
                                ROLLBACK; -- Desfaz as alterações realizadas na transação. Se o INSERT falhar após o UPDATE, por exemplo, a quantidade disponível será restaurada.
                            END;
                        THROW; -- Propaga o erro original para quem executou a procedure, preservando suas informações.
                    END CATCH
                END
            ELSE
                BEGIN
                    PRINT 'O livro não possui quantidade suficiente para realizar empréstimos.';
                END
END
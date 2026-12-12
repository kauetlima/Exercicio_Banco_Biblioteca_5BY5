CREATE OR ALTER PROCEDURE SP_Realiza_Devolucao
    @pID_Emprestimo INT
AS
BEGIN
    SET NOCOUNT ON;
    IF @pID_Emprestimo IS NULL
        BEGIN
            RAISERROR ('O parâmetro @pID_Emprestimo é obrigatório.', 16, 1);
            RETURN;
        END
    IF NOT EXISTS (SELECT 1
                   FROM   Emprestimo
                   WHERE  ID_Emprestimo = @pID_Emprestimo)
        BEGIN
            RAISERROR ('Empréstimo não encontrado no sistema.', 16, 1);
            RETURN;
        END
    DECLARE @ISBN AS VARCHAR (13);
    DECLARE @Qtd_Disponivel AS INT;
    DECLARE @Situacao AS VARCHAR (10);
    DECLARE @Data_Atual AS DATE = CAST (GETDATE() AS DATE);
    -- Foi utilizado o inner join para pegar a quantidade disponivel na tabela livro através o ISBN que é a PK
    SELECT @ISBN = e.ISBN,
           @Qtd_Disponivel = l.Quantidade_Disponivel,
           @Situacao = e.Situacao
    FROM   Emprestimo AS e
           INNER JOIN
           Livro AS l
           ON e.ISBN = l.ISBN
    WHERE  e.ID_Emprestimo = @pID_Emprestimo;
    IF @Situacao = 'Devolvido'
        BEGIN
            RAISERROR ('Esse empréstimo já foi devolvido.', 16, 1);
            RETURN;
        END
    -- ESSE BEGIN TRANSCTION FOI UTILIZADO CHAT GPT PARA AJUDAR A ENTENDER E REALIZAR O COMANDO
    BEGIN TRY
        -- Bloco TRY: tenta executar as operações, caso ocorra um erro de execução,o SQL Server direciona a execução para o CATCH.
        BEGIN TRANSACTION; -- Inicia uma transação para garantir que o UPDATE e o INSERT sejam confirmados ou desfeitos juntos.
        SET @Qtd_Disponivel += 1;
        UPDATE Livro
        SET    Quantidade_Disponivel = @Qtd_Disponivel
        WHERE  ISBN = @ISBN;
        UPDATE Emprestimo
        SET    Situacao       = 'Devolvido',
               Data_Devolucao = @Data_Atual
        WHERE  ID_Emprestimo = @pID_Emprestimo;
        COMMIT TRANSACTION; -- Confirma as alterações realizadas na transação após a execução bem-sucedida das operações.
        PRINT 'Devolução realizada com sucesso.';
    END TRY
    BEGIN CATCH
        -- Bloco CATCH: trata os erros capturados durante o TRY.
        IF @@TRANCOUNT > 0 --@@TRANCOUNT informa a quantidade de transações abertas na conexão atual.
            BEGIN
                PRINT 'Ocorreu um erro ao realizar a devolução do empréstimo.';
                ROLLBACK; -- Desfaz as alterações realizadas na transação. Se o INSERT falhar após o UPDATE, por exemplo, a quantidade disponível será restaurada.
            END;
        THROW; -- Propaga o erro original para quem executou a procedure, preservando suas informações.
    END CATCH
END
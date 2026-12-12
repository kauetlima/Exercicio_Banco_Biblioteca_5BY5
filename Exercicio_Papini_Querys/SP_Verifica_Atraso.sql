CREATE OR ALTER PROCEDURE SP_Atualiza_Atrasos
AS
BEGIN
    SET NOCOUNT ON;

    DECLARE @data_atual DATE = CAST(GETDATE() AS DATE)

    UPDATE Emprestimo
    SET Situacao = 'Atrasado'
    WHERE Data_Devolucao IS NULL
      AND Data_Prev_Devolucao < @data_atual;
END;


SELECT * FROM RPYDClaTipAge WHERE cCodPeriodo = '2018/09'
SELECT * FROM ResulRentAge
SELECT * FROM GENTOficinas

SELECT * FROM GenHOfiZonCom
SELECT * FROM KpyHTieDes
SELECT * FROM ResulRentAge
SELECT * FROM RPYDValIndCla
SELECT * FROM RPYHCntEgpAge
SELECT * FROM RPYHComCarAna
SELECT * FROM RpyHCtaRenAge
SELECT * FROM RPYHEstCarActEco
SELECT * FROM RPYHEstCarAho
SELECT * FROM RPYHEstCarAse
SELECT * FROM RPYHEstCarAtr
SELECT * FROM RPYHEstCarCas
SELECT * FROM RPYHEstCarCre
SELECT * FROM RPYHESTCARCRE_ACT_DESEM
SELECT * FROM RPYHEstCarCri
SELECT * FROM RPYHEstCliMixNet
SELECT * FROM RPYHEstCreRanAtr
SELECT * FROM RPYHEstEstGanPerAge
SELECT * FROM RpyHEstEvoCliMix
SELECT * FROM RPYHEstNumPer
SELECT * FROM RPYHEstOpe
SELECT * FROM RPYHEstPer_x_Age
SELECT * FROM RPYHEstPlaFijRanPla
SELECT * FROM RPYHEstRatMor
SELECT * FROM RPYHEstTasAho
SELECT * FROM RPYHEstTasCre
SELECT * FROM RPYHEvoMenAna
SELECT * FROM RPYHMetAgeEsc


select a.name, a.crdate, b.text
from sysobjects a inner join syscomments b
      on a.id = b.id
where b.text like '%RPYDClaTipAge%'

SP_HELPTEXT Rpy_RptClaTipAge_SP


Text
---------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------

/* ************************************************************************************************
* Copyright © 2012 CMAC Huancayo -. All rights reserved
*
* Objetivo:  DATOS PARA REPORTE DE CLASIFICACION DE AGENCIAS
*
* Escrito por:              CHACHI GAGO Roberto
* Email/Movil/Phone:        rchachi@cajahuancayo.com.pe
*
* Fecha creación: 2012/12/27
*
* Sistema / Modulo:			Reportes GPEI
*
* Modificaciones:
*	Fecha			Responsable		Descripción del cambio
*	2016.04.20		RCHACHI			SE MODIFICÓ EL SP PARA MOSTRAR HISTÓRIAL DE PUNTAJES SIN IMPORTAR LA ZONA
*
* Sintaxis de ejemplo:
*	EXEC Rpy_RptClaTipAge_SP 1, '', '', 0, ''
*	EXEC Rpy_RptClaTipAge_SP 2, '', '', 0, ''
*	EXEC Rpy_RptClaTipAge_SP 3, '', '', 0, ''
*	EXEC Rpy_RptClaTipAge_SP 4, '', 'R01', 0, ''
*	EXEC Rpy_RptClaTipAge_SP 5, '2012/11', 'R04', 0, '01,02'
*
**************************************************************************************************/ 
--CREATE PROCEDURE [dbo].[Rpy_RptClaTipAge_SP]

DECLARE
	@nCodOpcion INT,
	@cCodPeriodo CHAR(7),
	@cCodTipRep CHAR(3),
	@lIndAgeEPR BIT,
	@cCodZonCom VARCHAR(255)
/*
AS
BEGIN
*/
	--SET NOCOUNT ON

	IF @nCodOpcion = 1 -- LISTADO DE PERIODOS
	BEGIN
		SELECT DISTINCT cCodPeriodo FROM RPYDValIndCla
		ORDER BY cCodPeriodo DESC
	END

	IF @nCodOpcion = 2 -- TIPOS DE REPORTE
	BEGIN
		SELECT *
		FROM RPYTTipRepCla
		WHERE lEstadoReg = 1
	END

	IF @nCodOpcion = 3 -- TIPOS DE AGENCIA
	BEGIN
		SELECT lIndAgeEPR = 0, cDesTipAge = 'POSITIVO'
		UNION ALL
		SELECT lIndAgeEPR = 1, cDesTipAge = 'NEGATIVO'
	END

	IF @nCodOpcion = 4 -- COLORES QUE SE UTILIZAN PARA EL REPORTE SELECCIONADO
	BEGIN
		SELECT cCodTipRep, cNomTipRep, cDesTipRep, cObsTipRep,
				cColor1Rep, cColor2Rep, nOrdTipRep
		FROM RPYTTipRepCla
		WHERE lEstadoReg = 1
			AND cCodTipRep = @cCodTipRep
	END

	IF @nCodOpcion = 5 -- DATOS PARA REPORTE
	BEGIN
		DECLARE @TSQL VARCHAR(MAX)=''

		DECLARE @TmpZonCom TABLE(cCodZonCom CHAR(2))

		SET @TSQL = N'SELECT cCodZonCom FROM GENTZONCOM 
					 WHERE cCodZonCom IN ('''+ REPLACE(@cCodZonCom, ',', ''',''') + ''')'

		INSERT INTO @TmpZonCom EXEC (@TSQL)
	
		-- LISTADO DE AGENCIAS (RENTABLES O EPR) SEGUN LO SELECCIONADO
		SELECT cCodZonCom, cCodOficin
		INTO #TMPOFICINAS
		FROM RPYDValIndCla
		WHERE cCodIndCla = 'I011'
			AND cCodTipRep = 'R01'
			--AND cCodPeriodo = @cCodPeriodo
			--AND nValIndRep * CASE WHEN @lIndAgeEPR = 0 THEN 1 ELSE -1 END >= 0

		IF @@ROWCOUNT = 0
			INSERT INTO #TMPOFICINAS (cCodZonCom, cCodOficin)
				SELECT  A.cCodZonCom, A.cCodOficin
				FROM RPYDValIndCla B
					INNER JOIN GENTOficinas A
						ON A.cCodOficin = B.cCodOficin
							AND B.cCodIndCla = 'I001'
							--AND B.cCodPeriodo = @cCodPeriodo
				WHERE A.lConEstado = 1

		SELECT cCodPeriodo, nCodMetVig, cCodZonCom, cCodOficin,
				cCodIndCla, cCodTipRep, nValIndRep
		INTO #TMP_Datos 
		FROM RPYDValIndCla
		/*
		WHERE cCodPeriodo = @cCodPeriodo
			AND cCodTipRep = @cCodTipRep
			AND cCodOficin IN (SELECT cCodOficin FROM #TMPOFICINAS A
									INNER JOIN @TmpZonCom B
										ON A.cCodZonCom = b.cCodZonCom)
		*/

		-- ASIGNAR RESULTADO NETO MENSUAL PARA AGENCIAS EPR
		IF @lIndAgeEPR = 1
		BEGIN
			UPDATE #TMP_Datos
			SET nValIndRep = B.nValIndRep
			FROM #TMP_Datos A
				INNER JOIN (SELECT * FROM #TMP_Datos
							WHERE cCodIndCla = 'I015') B
					ON A.cCodOficin = B.cCodOficin
						AND A.cCodIndCla = 'I011'

			-- QUITAR Rentabilidad: Utilidad Neta/ Ingresos Financieros DEL REPORTE PARA AGENCIAS EPR
			DELETE FROM #TMP_Datos
			WHERE cCodIndCla = 'I014'
		END


		-- QUITAR Utilidad Neta Mensual DE LOS REPORTES
		DELETE FROM #TMP_Datos
		WHERE cCodIndCla = 'I015'


		DECLARE @cCodPerAnt CHAR(7)

		SELECT @cCodPerAnt = CONVERT(CHAR(7),(DATEADD(DAY, -1, CAST(@cCodPeriodo + '/01' AS DATE))), 111)
	
		SELECT 
			--cCodPeriodo = @cCodPeriodo, 
			A.cCodOficin, C.cCodCriCla, A.cCodTipRep,
			nPunPerAct = MAX(CASE WHEN A.cCodPeriodo = @cCodPeriodo AND C.cCodIndCla = 'I999' THEN nValIndRep END),
			nTipAgeAct = MAX(CASE WHEN A.cCodPeriodo = @cCodPeriodo AND C.cCodIndCla = 'I000' THEN nValIndRep END),
			cTipAgeAct = MAX(CASE WHEN A.cCodPeriodo = @cCodPeriodo AND C.cCodIndCla = 'I000' THEN B.cDesTipAge END),
			nPunPerAnt = MAX(CASE WHEN A.cCodPeriodo = @cCodPerAnt AND C.cCodIndCla = 'I999' THEN nValIndRep END),
			nTipAgeAnt = MAX(CASE WHEN A.cCodPeriodo = @cCodPerAnt AND C.cCodIndCla = 'I000' THEN nValIndRep END),
			cTipAgeAnt = MAX(CASE WHEN A.cCodPeriodo = @cCodPerAnt AND C.cCodIndCla = 'I000' THEN B.cDesTipAge END)
		INTO #TmpResPunAnt				
		FROM RPYDValIndCla A						
			INNER JOIN RPYDIndCriCla C
				ON A.cCodIndCla = C.cCodIndCla
			LEFT JOIN RPYDClaTipAge B
				ON A.cCodPeriodo = B.cCodPeriodo
					AND CAST(A.nValIndRep AS INTEGER) = B.nPesTipAge
		WHERE A.cCodIndCla IN ('I999', 'I000')
			AND C.cCodCriCla = 'C99'
			--AND A.cCodPeriodo IN (@cCodPerAnt, @cCodPeriodo)
		GROUP BY A.cCodOficin, C.cCodCriCla, A.cCodTipRep

		--=====
		SELECT B.*
		FROM RPYDClaTipAge B
		WHERE cCodPeriodo = '2018/09'

		SELECT 
			A.cCodOficin,
			TipAge = CAST(A.nValIndRep AS INTEGER) 			
		INTO #curTemp00					-- DROP TABLE #curTemp00
		FROM RPYDValIndCla A	
		WHERE A.cCodIndCla IN ('I999', 'I000')		
			AND cCodPeriodo = '2018/09'
			AND CAST(A.nValIndRep AS INTEGER) IN ('0','1','2','3','4')
		ORDER BY cCodOficin

		SELECT * FROM #curTemp00

		SELECT 
			A.*, B.cDesTipAge		 
		FROM #curTemp00 A
			INNER JOIN RPYDClaTipAge B
				ON B.nPesTipAge = A.TipAge
		WHERE B.cCodPeriodo = '2018/09'
		ORDER BY A.cCodOficin

		SELECT B.*
		FROM RPYDClaTipAge B
		WHERE cCodPeriodo = '2018/09'

		--=====

		SELECT A.cCodPeriodo, A.nCodMetVig, A.cCodZonCom, A.cCodOficin, B.cCodCriCla, A.cCodIndCla, A.cCodTipRep, A.nValIndRep,
				B.nPunPerAct, B.cTipAgeAct, B.nPunPerAnt, B.cTipAgeAnt, nTipEvoAge = B.nTipAgeAct - B.nTipAgeAnt
		INTO #TMPFINAL
		FROM #TMP_Datos A
			LEFT JOIN #TmpResPunAnt B
				ON A.cCodPeriodo = B.cCodPeriodo
					AND A.cCodOficin = B.cCodOficin
		WHERE A.cCodIndCla <> 'I000'

	
		-- DATOS PARA REPORTE
		SELECT C.cCodPeriodo, A.cCodCriCla, A.cDesCriCla, C.cCodIndCla, B.cDesIndCla,
				nPesTipInd = CASE WHEN @lIndAgeEPR = 0 THEN F.nPesTipInd ELSE F.nPesTipEPR END,
				nPorTipInd = CASE WHEN @lIndAgeEPR = 0 THEN F.nPorTipInd ELSE F.nPorTipEPR END / 100,
				cTipDatInd = CASE WHEN @cCodTipRep = 'R03' THEN 'P' -- LOS VALORES SON MOSTRADOS EN PORCENTAJE
									WHEN @cCodTipRep = 'R04' AND C.cCodIndCla <> 'I999' THEN 'D' -- LOS VALORES SON MOSTRADOS CON DECIMALES
									ELSE B.cTipDatInd END,
				E.cCodZonCom, E.cNomZonCom, C.cCodOficin, Oficina = C.cCodOficin + ' - ' + D.cDesOficin,
				C.nValIndRep, F.nOrdCriInd, F.nOrdTipInd,
				C.nPunPerAct, C.cTipAgeAct, C.nPunPerAnt, C.cTipAgeAnt, C.nTipEvoAge
		INTO #TMPFINAL00
		FROM #TMPFINAL C
			INNER JOIN RPYDIndCriCla F
				ON C.nCodMetVig = F.nCodMetVig
					AND C.cCodIndCla = F.cCodIndCla
			INNER JOIN RPYMIndClaAge B
				ON B.cCodIndCla = F.cCodIndCla
			INNER JOIN RPYMCriClaAge A
				ON A.cCodCriCla = F.cCodCriCla
			INNER JOIN GENTOficinas D
				ON C.cCodOficin = D.cCodOficin
			INNER JOIN GENTZonCom E
				ON C.cCodZonCom = E.cCodZonCom
		ORDER BY F.nOrdCriInd, F.nOrdTipInd
				
		/*
		DROP TABLE #TMP_Datos
		DROP TABLE #TMPOFICINAS
		DROP TABLE #TmpResPunAnt
		DROP TABLE #TMPFINAL
		*/
	END

	SELECT * FROM #TMPFINAL00

END




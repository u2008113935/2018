
SP_HELPTEXT KPY_ResCliDesPer_SP
SP_HELPTEXT KPY_ResCliDesPer_SP

---------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------
/***********************************************************************************************************************************************************************************************
*	Copyright © 2014 CMAC Huancayo -. All rights reserved.  
*                                           
*	Objetivo :	Reporte resumen de clientes desertores de creditos
*  
*	Escrito por: 			Astuhuamán Aliaga, Fernando Elias
*	Email/Movil/Phone:		fastuhuaman@cajahuancayo.com.pe
*  
*	Fecha creacion: 2014.05.19
*  
*	Sistema / Modulo:	VITALIS / CREDITOS
*
*	Modificaciones:    
*		Fecha  		Responsable		Descripcion del cambio	
*		20140910	LCUNYA			Se corrigió obtención del periodo como filtro (@cCodPerBus)
*
*	Sintaxis de ejemplo:  
		EXEC KPY_ResCliDesPer_SP 'A'
*
***********************************************************************************************************************************************************************************************/  
--CREATE PROCEDURE KPY_ResCliDesPer_SP
	--DECLARE
	--@x_cCodTipBus	CHAR(1)
	
/*AS
SET NOCOUNT ON
BEGIN	
*/
	--==================================
	-- DECLARA VARIABLES
	--==================================
	--DECLARE @cCodPeriod	CHAR(7), @cCodPerBus CHAR(7)

	--SET @cCodPeriod = '2018/09'
	--SELECT @cCodPeriod = MAX(cCodPeriod)
	--FROM KPYDHisCliDes

	--SELECT @cCodPeriod

	--IF @x_cCodTipBus = 'A' -- MES ACTUAL
	--	SET @cCodPerBus = CONVERT(CHAR(7),DATEADD(M,-1,GETDATE()),120) 
	--ELSE -- POSIBLES DESERTORES
	--	SET @cCodPerBus = CONVERT(CHAR(7),GETDATE(),120) 

	--SELECT @cCodPerBus

	--=============================================
	-- CONSOLIDA INFORMACIÓN 
	--=============================================
	DECLARE @cCodPeriod	CHAR(7)

	SET @cCodPeriod = '2018/09'
	
	--INSERT INTO #curTab01
	SELECT 
		A.cCodClient,
		--@cCodPeriod AS cCodPeriod , 
		A.cCodPeriod , A.cPerDesCli , 
		B.cCodOficin, B.cDesOficin , 		--COUNT(A.cCodCtaCre) AS nNumCli
		A.cCodCtaCre, A.dFecCulCre
	--INTO #curTab00							-- drop table #curTab00
	INTO #curTab01						-- DROP TABLE #curTab01
	FROM KPYDHisCliDes A
		RIGHT JOIN GENTOficinas B
			ON A.cCodOficin = B.cCodOficin		
		
	WHERE B.cCodOficin <> '001'
		AND B.lConEstado = 1
		--AND A.dFecCulCre >= '20141001'
		--AND A.cPerDesCli = REPLACE(@cCodPeriod,'/','-') --'2018-09'--@cCodPerBus
		--AND A.cCodPeriod = @cCodPeriod
	--GROUP BY A.cCodPeriod , B.cCodOficin, B.cDesOficin
	ORDER BY B.cCodOficin

DELETE FROM #curTab01

SELECT * FROM #curTab01

SELECT 
	*
INTO #curTab001					-- DROP TABLE #curTab001
FROM #curTab01
WHERE cCodPeriod >= '2015/01'
ORDER BY cCodPeriod

SELECT * FROM #curTab001
WHERE cCodPeriod = '2018/09'
	AND cPerDesCli = '2018-09'

SELECT
	 COUNT(cCodCtaCre)
FROM #curTab001
WHERE cCodPeriod = '2018/08'
	AND cPerDesCli = '2018-08'


SELECT
	 *
INTO #curTab0001
FROM #curTab001
WHERE cCodPeriod = '2018/09'
	AND cPerDesCli = '2018-09'

DELETE FROM #curTab0001
SELECT * FROM #curTab0001



	SELECT DISTINCT cCodPeriod, cPerDesCli FROM #curTab001
	WHERE REPLACE(cCodPeriod,'/','-') = cPerDesCli
	ORDER BY cCodPeriod, cPerDesCli


DECLARE @cCodPeriod1 CHAR(7), @cPerDesCli1 CHAR(7)			  		
			
DECLARE cCursor89 CURSOR FOR	
		
	SELECT DISTINCT cCodPeriod, cPerDesCli FROM #curTab001
	WHERE REPLACE(cCodPeriod,'/','-') = cPerDesCli
	ORDER BY cCodPeriod, cPerDesCli			

OPEN cCursor89
FETCH cCursor89 INTO @cCodPeriod1, @cPerDesCli1
WHILE (@@FETCH_STATUS=0)
BEGIN	

	INSERT INTO #curTab0001
	SELECT
		 *	
	FROM #curTab001
	WHERE cCodPeriod = @cCodPeriod1
		AND cPerDesCli = @cPerDesCli1

FETCH cCursor89 INTO @cCodPeriod1, @cPerDesCli1
END
CLOSE cCursor89
DEALLOCATE cCursor89

--==========================

SELECT * FROM #curTab0001


SELECT
	 COUNT(cCodCtaCre)
FROM #curTab0001
WHERE cCodPeriod = '2018/09'
	AND cPerDesCli = '2018-09'



--END
-- (5024 row(s) affected)

SELECT * FROM #curTab001

SELECT 
	cCodPeriod,
	COUNT(cCodCtaCre) 
FROM #curTab0001
GROUP BY cCodPeriod
ORDER BY cCodPeriod


SELECT 
	A.* , E.cNroDocIde, E.cCodClaPer
INTO #curTab02									-- DROP TABLE #curTab02
FROM #curTab0001 A
	INNER JOIN CMACHYOCLI.dbo.CLIMClientes E
		ON E.cCodCliente = A.cCodClient


SELECT
	 COUNT(cCodCtaCre)
FROM #curTab02
WHERE cCodPeriod = '2018/09'
	AND cPerDesCli = '2018-09'


SELECT  
	--A.cCodClient, 
	A.*,
	CCLAFIN,
	CAL_MES = CASE 
					--WHEN A.NPORCAL0 <= 100.00 AND CCLAFIN = 0 THEN 'NORMAL' 
					WHEN CCLAFIN = 0 THEN 'NORMAL' 
					WHEN CCLAFIN = 1 THEN 'CPP' 
					WHEN CCLAFIN = 2 THEN 'DEFICIENTE' 
					WHEN CCLAFIN = 3 THEN 'DUDOSO' 
					WHEN CCLAFIN = 4 THEN 'PERDIDA' 
					ELSE 'NO REGISTRA' END
	--ISNULL(B.ncanent,0) AS nCanEntUlt, ISNULL(B.cclafin,0) AS cClaFinUlt 
	--ISNULL(C.ncanent,0) AS nCanEntPen, ISNULL(C.cclafin,0) AS cClaFinPen, 
	--ISNULL(D.ncanent,0) AS nCanEntAnt, ISNULL(D.cclafin,0) AS cClaFinAnt
INTO #curClaFinCli																-- DROP TABLE #curClaFinCli
FROM #curTab02 A
	--LEFT JOIN [CRICMACHYO_DIARIO].DBO.URIRCCMAE B WITH (NOLOCK)
	LEFT JOIN [CRICMACHYO].DBO.URIRCCMAE B WITH (NOLOCK)
		ON A.cNroDocIde = B.CNUDOCI
		AND B.CTIDOCI = '1'
		AND A.ccodclaper =  B.CTIPPER
	--LEFT JOIN [CRICMACHYO_DIARIO].DBO.URIRCCMAE_1 C WITH (NOLOCK)
	--LEFT JOIN [CRICMACHYO].DBO.URIRCCMAE_1 C WITH (NOLOCK)
	--	ON A.cNroDocIde = C.CNUDOCI
	--	AND C.CTIDOCI = '1'
	--	AND A.ccodclaper =  C.CTIPPER		
	----LEFT JOIN [CRICMACHYO_DIARIO].DBO.URIRCCMAE_2 D WITH (NOLOCK)
	--LEFT JOIN [CRICMACHYO].DBO.URIRCCMAE_2 D WITH (NOLOCK)
	--	ON A.cNroDocIde = D.CNUDOCI
	--	AND D.CTIDOCI = '1'
	--	AND A.ccodclaper =  D.CTIPPER				
		
SELECT * FROM #curClaFinCli

SELECT 
	cCodPeriod,-- CAL_MES,
	COUNT(cCodCtaCre)
FROM #curClaFinCli
--WHERE cCodPeriod = '2018/09'
	--AND cPerDesCli = '2018-09'
GROUP BY cCodPeriod--, CAL_MES
ORDER BY cCodPeriod--, CAL_MES


SELECT 
	A.* , B.nCanEntUlt, --B.nCanEntPen, B.nCanEntAnt ,
	B.cClaFinUlt + ' - ' + C1.cDesClaCar AS cClaFinUlt 
	--B.cClaFinPen + ' - ' + C2.cDesClaCar AS cClaFinPen, 
	--B.cClaFinAnt + ' - ' + C3.cDesClaCar AS cClaFinAnt
INTO #curMesSel								-- DROP TABLE #curMesSel
FROM #curTab02 A
	INNER JOIN #curClaFinCli B
		ON A.cCodClient = B.cCodClient
	--INNER JOIN KPYTClaCarter C1 
		--ON C1.cCodClaUri = B.cClaFinUlt
	--INNER JOIN KPYTClaCarter C2 
	--	ON C2.cCodClaUri = B.cClaFinPen
	--INNER JOIN KPYTClaCarter C3 
	--	ON C3.cCodClaUri = B.cClaFinAnt




SELECT * FROM #curMesSel
WHERE cCodPeriod = '2018/09'
	AND cPerDesCli = '2018-09'

SELECT 
	cClaFinUlt, COUNT(cCodCtaCre)
FROM #curMesSel
WHERE cCodPeriod = '2018/09'
	AND cPerDesCli = '2018-09'
GROUP BY cClaFinUlt


--==== DESERTORES MALOS ====

SELECT 
	cPerDesCli = '',
	cCodClient = CLI.cCodCliente, CLIM.cCodSbs, cNroDocIde =  ISNULL(CLIM.cNroDocIde,CLIM.cNroDocTri),
	dFecDesCre = CONVERT(DATE, CRE.dFecDesCre), dFecCulCre = CONVERT(DATE, CRE.dFecCulCre), 
	CRE.cCodCtaCre,CRE.cCodUsuAna, CRE.cCodOficin, O.cDesOficin, ZON1.nCodZona,ZON1.cDesZona, ZON1.cAbrZona 	 			
INTO #curCancel00								--  DROP TABLE #curCancel00

FROM HYO00402.SOFCMACHYO.dbo.KPYMCRECONVEN CRE
	INNER JOIN HYO00402.SOFCMACHYO.dbo.[GENMCRECLI] CLI 
		ON CLI.cCodCtaCre = CRE.cCodCtaCre
	INNER JOIN HYO00402.CMACHYOCLI.dbo.[CLIMCLIENTES] CLIM 
		ON CLIM.cCodCliente = CLI.cCodCliente
	
	INNER JOIN HYO00402.SOFCMACHYO.dbo.[GENTOficinas] O 
		ON O.cCodOficin = CRE.cCodOficin 
		AND O.lConEstado = '1'			
	INNER JOIN HYO00402.SOFCMACHYO.dbo.[Gentofizonas] GOZ
		ON GOZ.cCodOficin = O.cCodOficin 
		AND GOZ.lEstZonOfi = '1'
	INNER JOIN HYO00402.SOFCMACHYO.dbo.[GentZonas] ZON1
		ON ZON1.nCodZona = GOZ.nCodZona		
				 														
WHERE
	CRE.cEstCreCon IN ('G')
	--AND CRE.dFecCulCre >= '20140101'
ORDER BY CRE.dFecCulCre

SELECT * FROM #curCancel00

CREATE NONCLUSTERED INDEX #curCancel00_cCodClient_IXN ON #curCancel00(cCodClient)
CREATE NONCLUSTERED INDEX #curCancel00_cNroDocIde_IXN ON #curCancel00(cNroDocIde)
CREATE NONCLUSTERED INDEX #curCancel00_cCodCtaCre_IXN ON #curCancel00(cCodCtaCre)
CREATE NONCLUSTERED INDEX #curCancel00_cCodSbs_IXN ON #curCancel00(cCodSbs)


SELECT	 	
	cPerDesCli = LEFT(dFecCulCre,7),	
	cCodClient,cCodSbs,cNroDocIde,cCodCtaCre,dFecCulCre,cCodUsuAna,cCodOficin,cDesOficin,nCodZona,cDesZona,cAbrZona
INTO #curCancel01								-- DROP TABLE #curCancel01
FROM #curCancel00
WHERE dFecCulCre IS NOT NULL

SELECT * FROM #curCancel01
-- 1,162,005

SELECT * FROM #curCancel01
WHERE cPerDesCli >= '2014-02'

--=================================================================================

SELECT 
	*
INTO #curCancel02				-- DROP TABLE #curCancel01
FROM #curCancel01
WHERE cCodClient = '107010706136'
	AND cPerDesCli IN (	SELECT MAX(cPerDesCli)
						FROM #curCancel01
						WHERE cCodClient = '107010706136'
					  )

SELECT * FROM #curCancel02
DELETE FROM #curCancel02

CREATE NONCLUSTERED INDEX #curCancel01_cCodClient_IXN ON #curCancel01(cCodClient)
CREATE NONCLUSTERED INDEX #curCancel01_cNroDocIde_IXN ON #curCancel01(cNroDocIde)
CREATE NONCLUSTERED INDEX #curCancel01_cCodCtaCre_IXN ON #curCancel01(cCodCtaCre)
CREATE NONCLUSTERED INDEX #curCancel01_cCodSbs_IXN ON #curCancel01(cCodSbs)

CREATE NONCLUSTERED INDEX #curCancel02_cCodClient_IXN ON #curCancel02(cCodClient)
CREATE NONCLUSTERED INDEX #curCancel02_cNroDocIde_IXN ON #curCancel02(cNroDocIde)
CREATE NONCLUSTERED INDEX #curCancel02_cCodCtaCre_IXN ON #curCancel02(cCodCtaCre)
CREATE NONCLUSTERED INDEX #curCancel02_cCodSbs_IXN ON #curCancel02(cCodSbs)


--=== CURSOR ===
DECLARE @cCodClient CHAR(12)
			
DECLARE cCursor10 CURSOR FOR	
		
	SELECT DISTINCT cCodClient FROM #curCancel01 ORDER BY cCodClient				

OPEN cCursor10
FETCH cCursor10 INTO @cCodClient
WHILE (@@FETCH_STATUS=0)
BEGIN	

	INSERT INTO #curCancel02
	SELECT 
		TOP 1 
		*	
	FROM #curCancel01 
	WHERE cCodClient = @cCodClient
		AND dFecCulCre IN (	SELECT MAX(dFecCulCre)
							FROM #curCancel01 
							WHERE cCodClient = @cCodClient
						  )																

FETCH cCursor10 INTO @cCodClient
END
CLOSE cCursor10
DEALLOCATE cCursor10
--=== CURSOR ===

SELECT * FROM #curCancel02
WHERE cPerDesCli >= '2014-01'
ORDER BY cPerDesCli

--=================================================================================
CREATE NONCLUSTERED INDEX #curCancel01_cCodClient_IXN ON #curCancel01(cCodClient)
CREATE NONCLUSTERED INDEX #curCancel01_cNroDocIde_IXN ON #curCancel01(cNroDocIde)
CREATE NONCLUSTERED INDEX #curCancel01_cCodCtaCre_IXN ON #curCancel01(cCodCtaCre)
CREATE NONCLUSTERED INDEX #curCancel01_cCodSbs_IXN ON #curCancel01(cCodSbs)

SELECT * FROM #curCancel01

SELECT * FROM #curCancel01
WHERE cCodClient IN ( SELECT DISTINCT cCodClient FROM #curTab0001
					  WHERE cCodPeriod = '2015/01')
ORDER BY cPerDesCli

SELECT 
	cPerDesCli
FROM #curCancel01
GROUP BY cPerDesCli
ORDER BY cPerDesCli

SELECT * FROM #curCancel01
WHERE LEFT(dFecCulCre,7) >= '2014-10' 
	AND LEFT(dFecCulCre,7) <= '2014-12' 
ORDER BY dFecCulCre
-- 53,691

--=== ACTUALIZANDO LAS TABLAS ====

SELECT * FROM #curCancel01
WHERE LEFT(dFecCulCre,7) <= '2014-09' 
	--AND LEFT(dFecCulCre,7) <= '2014-12' 
ORDER BY dFecCulCre
-- 101,632

-- DELETE FROM #curCancel02

INSERT INTO #curCancel02
SELECT 
	DISTINCT cPerDesCli,cCodClient,cCodCtaCre,dFecCulCre, cPerDesCli1 = '2018/09' --'2016/01'
--INTO #curCancel02
FROM #curCancel01
WHERE LEFT(dFecCulCre,7) <= '2018-05' --'2015-09' 
	AND cCodClient NOT IN ( SELECT 
								DISTINCT A.cCodClient
							FROM #curTab0001 A
							WHERE A.cCodPeriod = '2018/09') --'2016/01'
ORDER BY cPerDesCli


SELECT 
	cPerDesCli = cPerDesCli1, cCodClient, cCodCtaCre, dFecCulCre
FROM  #curCancel02


SELECT 
	cPerDesCli = cPerDesCli1, DesertoresMalos = COUNT(cCodCtaCre)
FROM  #curCancel02
GROUP BY cPerDesCli1
ORDER BY cPerDesCli1




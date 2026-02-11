
/*

SELECT *
FROM GENTTipVia
WHERE bCodEstReg = 1
AND cNomTipVia LIKE '%FUNDO%'



-- select *
-- from KPYTSubTipCre where cDesSubCre like '%fianza%'
-- SELECT * FROM KPYHSALCARTOT A WHERE A.cCodTipCre+A.cCodProduc+A.cCodSubPro IN ('020212','110206','120210','130212') AND DFECPROCES = '2017.12.05'

-- 201609

SELECT DISTINCT B.cCodCliente
INTO #CURCLI201712 -- select DISTINCT CCODCLIENTE from #CURCLI201609
FROM KPYHSALCARTOT A -- DROP TABLE #CURCLI201712
	INNER JOIN GENMCRECLI B
		ON A.ccodctacre = B.cCodCtaCre 
WHERE A.dFecProces = '2017.12.31'
	AND A.CESTCRECON IN ('F','H')
	AND A.cCodTipCre+A.cCodProduc+A.cCodSubPro 
		NOT IN ('020212','110206','120210','130212')


SELECT DISTINCT B.cCodCliente
--INTO #CURCLI201712 -- DROP TABLE #CURCLI201709
FROM KPYHSALCARTOT A
	INNER JOIN GENMCRECLI B
		ON A.ccodctacre = B.cCodCtaCre 
WHERE A.dFecProces = '2017.12.31'
	AND A.CESTCRECON IN ('F','H')
	AND A.cCodTipCre+A.cCodProduc+A.cCodSubPro 
		NOT IN ('020212','110206','120210','130212')


----------------------------------------------

DECLARE @lnNumTotCli201712 NUMERIC(14,4),
		@lnNumCliRur2017 NUMERIC(14,4),@lnRes2017 numeric(14,2)
SELECT @lnNumTotCli201712 = COUNT(*)
FROM #CURCLI201712 A

SELECT @lnNumCliRur2017 = COUNT(*)
FROM #CURCLI201712 A
	INNER JOIN CMACHYOCLI.DBO.CLIMDirecc B
		ON A.cCodCliente = B.cCodCliente 
	INNER JOIN GENTZONA C
		ON B.cCodDepart = C.cCodDepart
		AND B.cCodProvin = C.cCodProvin
		AND B.cCodDistri = C.cCodDistri
		AND B.cCodZona = C.cCodZona
WHERE B.bDirPredet = 1
	AND B.lEstDirecc = 1
	AND C.cCondZon = 'R'

SELECT @lnNumCliRur2017,@lnNumTotCli201712
SELECT @lnRes2017 = (@lnNumCliRur2017/@lnNumTotCli201712)*100.00
SELECT @lnRes2017

----------------------------------------------

DECLARE @lnNumTotCli201712 NUMERIC(14,4),
		@lnNumCliRur2017 NUMERIC(14,4),@lnRes2017 numeric(14,2)

SELECT @lnNumTotCli201712 = COUNT(*)
FROM #CURCLI201712 A


SELECT @lnNumCliRur2017 = COUNT(*)
FROM #CURCLI201712 A
	INNER JOIN CMACHYOCLI.DBO.CLIMDirecc B
		ON A.cCodCliente = B.cCodCliente 
	INNER JOIN GENTZONA C
		ON B.cCodDepart = C.cCodDepart
		AND B.cCodProvin = C.cCodProvin
		AND B.cCodDistri = C.cCodDistri
		AND B.cCodZona = C.cCodZona
WHERE B.bDirPredet = 1
	AND B.lEstDirecc = 1
	AND C.cCondZon = 'R'

SELECT @lnNumCliRur2017,@lnNumTotCli201709
SELECT @lnRes2017 = (@lnNumCliRur2017/@lnNumTotCli201709) * 100.00
SELECT @lnRes2017

*/

--======================================================================


SET LANGUAGE spanish;
		
DECLARE @nTipCambio1 MONEY
SET @nTipCambio1 = (
SELECT nTipCamFij
FROM GENTTipCambio
WHERE LEFT(CAST(dFecTipCam AS DATE),10) ='2018-01-01')	

SELECT 
	CodigoCliente = CLI.cCodCliente, 	
	CodigoCredito = CRE.cCodCtaCre, MontoDesembolso = CRE.nMonCapDes ,
	Moneda = CASE cre.cCodTipMon
					WHEN '1' THEN 'SOLES'
					WHEN '2' THEN 'DOLARES'
					END ,
	TipoCambio = @nTipCambio1,
	MontoDesembolsoSoles =	CASE cre.cCodTipMon
									WHEN '1' THEN CRE.nMonCapDes
									WHEN '2' THEN @nTipCambio1 * CRE.nMonCapDes
									END	,				
	SaldoCapital = (CASE WHEN CRE.cEstCreCon IN ('F', 'H')
						THEN (CRE.nMonCapDes - CRE.nMonCapPag) 
							* CASE WHEN CRE.cCodTipMon = '2' 
									THEN @nTipCambio1 ELSE 1 END
									ELSE 0 END)	,			
	SaldoVencido = (CASE WHEN CRE.cEstCreCon = 'F' and CRE.nMonSalVen > 0
									THEN CRE.nMonSalVen * CASE WHEN CRE.cCodTipMon = '2' 
									THEN @nTipCambio1 ElSE 1 END
										ELSE 0 END) ,
	SaldoJudicial = (CASE WHEN CRE.cEstCreCon = 'H' THEN CRE.nMonSalVen 
										* CASE WHEN CRE.cCodTipMon = '2'
									THEN @nTipCambio1 ELSE 1 END
									ELSE 0 END) ,
	SaldoRefinanciado = (CASE WHEN CRE.cEstCreCon = 'F' AND CRE.nMonSalNor > 0 
										AND CRE.cCodRefina = 'S'
									THEN CRE.nMonSalNor	* CASE WHEN CRE.cCodTipMon = '2' 
									THEN @nTipCambio1 ELSE 1 END
									ELSE 0 END)	,					
	FechaDesembolso	= LEFT(CAST(CRE.dFecDesCre AS DATE),10) , CRE.cCodTipMon ,		
	TipoCredito = STC.cDesTipCre, ProductoCredito = STC.cDesProCre, 
	SubProductoCredito = STC.cDesSubCre ,	
	TEM = CRE.nTasintCom, CuotasAprobadas = CRE.nNumCuoApr,	
	CodigoAsesor = CRE.cCodUsuAna

INTO #curDic2017			-- DROP TABLE #curDic2017

FROM KPYMCRECONVEN CRE
	INNER JOIN [GENMCRECLI] CLI 
		ON CLI.cCodCtaCre = CRE.cCodCtaCre
	INNER JOIN [KPYTSUBTIPCRE] STC
		ON CRE.cCodTipCre = STC.cCodTipCre 
		AND CRE.cCodProduc = STC.cCodProduc 
		AND CRE.cCodSubPro = STC.cCodSubPro 
		AND STC.lEstado = '1'	
WHERE CRE.CESTCRECON IN ('F','H')


SELECT * FROM #curDic2017

SELECT * 
INTO #curDic201701
FROM #curDic2017
WHERE SaldoCapital > 0

SELECT 
	SaldoCapital = SUM(SaldoCapital)
FROM #curDic201701

--==================================================================

SET LANGUAGE spanish;
		
DECLARE @nTipCambio MONEY
SET @nTipCambio = (
SELECT nTipCamFij
FROM GENTTipCambio
WHERE LEFT(CAST(dFecTipCam AS DATE),10) ='2018-01-01')	

SELECT 
	CodigoCliente = CLI.cCodCliente, 	
	CodigoCredito = CRE.cCodCtaCre, MontoDesembolso = CRE.nMonCapDes ,
	Moneda = CASE cre.cCodTipMon
					WHEN '1' THEN 'SOLES'
					WHEN '2' THEN 'DOLARES'
					END ,
	TipoCambio = @nTipCambio,
	MontoDesembolsoSoles =	CASE cre.cCodTipMon
									WHEN '1' THEN CRE.nMonCapDes
									WHEN '2' THEN @nTipCambio * CRE.nMonCapDes
									END	,				
	SaldoCapital = (CASE WHEN CRE.cEstCreCon IN ('F', 'H')
						THEN (CRE.nMonCapDes - CRE.nMonCapPag) 
							* CASE WHEN CRE.cCodTipMon = '2' 
									THEN @nTipCambio ELSE 1 END
									ELSE 0 END)	,			
	SaldoVencido = (CASE WHEN CRE.cEstCreCon = 'F' and CRE.nMonSalVen > 0
									THEN CRE.nMonSalVen * CASE WHEN CRE.cCodTipMon = '2' 
									THEN @nTipCambio ElSE 1 END
										ELSE 0 END) ,
	SaldoJudicial = (CASE WHEN CRE.cEstCreCon = 'H' THEN CRE.nMonSalVen 
										* CASE WHEN CRE.cCodTipMon = '2'
									THEN @nTipCambio ELSE 1 END
									ELSE 0 END) ,
	SaldoRefinanciado = (CASE WHEN CRE.cEstCreCon = 'F' AND CRE.nMonSalNor > 0 
										AND CRE.cCodRefina = 'S'
									THEN CRE.nMonSalNor	* CASE WHEN CRE.cCodTipMon = '2' 
									THEN @nTipCambio ELSE 1 END
									ELSE 0 END)	,					
	FechaDesembolso	= LEFT(CAST(CRE.dFecDesCre AS DATE),10) , CRE.cCodTipMon ,		
	TipoCredito = STC.cDesTipCre, ProductoCredito = STC.cDesProCre, 
	SubProductoCredito = STC.cDesSubCre ,	
	TEM = CRE.nTasintCom, CuotasAprobadas = CRE.nNumCuoApr,	
	CodigoAsesor = CRE.cCodUsuAna

INTO #curCliRur00				-- DROP TABLE #curCliRur00

FROM KPYMCRECONVEN CRE
	INNER JOIN [GENMCRECLI] CLI 
		ON CLI.cCodCtaCre = CRE.cCodCtaCre
	INNER JOIN [KPYTSUBTIPCRE] STC
		ON CRE.cCodTipCre = STC.cCodTipCre 
		AND CRE.cCodProduc = STC.cCodProduc 
		AND CRE.cCodSubPro = STC.cCodSubPro 
		AND STC.lEstado = '1'
	INNER JOIN CMACHYOCLI.DBO.CLIMDirecc B
		ON CLI.cCodCliente = B.cCodCliente 
	INNER JOIN GENTZONA C
		ON B.cCodDepart = C.cCodDepart
		AND B.cCodProvin = C.cCodProvin
		AND B.cCodDistri = C.cCodDistri
		AND B.cCodZona = C.cCodZona
WHERE CRE.CESTCRECON IN ('F','H')
	--AND CRE.cCodTipCre + CRE.cCodProduc + CRE.cCodSubPro 
		--NOT IN ('020212','110206','120210','130212')
	AND B.bDirPredet = 1
	AND B.lEstDirecc = 1
	AND C.cCondZon = 'R'

-- 114,312

SELECT * FROM #curCliRur00

SELECT * 
INTO #curCliRur01
FROM #curCliRur00
WHERE SaldoCapital > 0

--===========================

SELECT 
	SaldoCapital =  SUM(SaldoCapital),
	Cuentas = COUNT(CodigoCredito),  
	Clientes = COUNT(DISTINCT CodigoCliente)	
FROM #curDic201701


SELECT
	SaldoCapital =  SUM(SaldoCapital),
	Cuentas = COUNT(CodigoCredito),  
	Clientes = COUNT(DISTINCT CodigoCliente)	
FROM #curCliRur01


--===============================================

DROP TABLE #curCliRur00
DROP TABLE #curCliRur01
DROP TABLE #curDic201701
DROP TABLE #curDic2017


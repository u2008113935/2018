
---------------------------------------------------------------------
-- DETALLE CARTERA REFINANCIADA MOROSA CATEGORIA DE RIESGO
---------------------------------------------------------------------

SET LANGUAGE spanish;
		
DECLARE @nTipCambio MONEY
SET @nTipCambio = 
			(SELECT nTipCamFij
			 FROM GENTTipCambio
			 WHERE LEFT(CAST(dFecTipCam AS DATE),10) ='2018-05-01')				
				
SELECT 	
	Anio=  YEAR(CRE.DFECDESCRE), Mes = MONTH (CRE.DFECDESCRE), 
	NombreMes = DATENAME(MONTH, CRE.DFECDESCRE),											
	CRE.cCodCtaCre, CodigoCliente = CLI.cCodCliente, CRE.cCodSolCre, 
	CRE.cCodTipCre , CRE.cCodProduc , 
	CRE.cCodSubPro, MontoDesembolso = CRE.nMonCapDes,
	Moneda = CASE cre.cCodTipMon
					WHEN '1' THEN 'SOLES'
					WHEN '2' THEN 'DOLARES'
			 END,
	MontoDesembolsoSoles = 
			CASE cre.cCodTipMon
				WHEN '1' THEN CRE.nMonCapDes
				WHEN '2' THEN @nTipCambio * CRE.nMonCapDes
			END,								

	SaldoCapital = (CASE 
						WHEN CRE.cEstCreCon IN ('F', 'H') 
								THEN (CRE.nMonCapDes - CRE.nMonCapPag) * 
								CASE 
									WHEN CRE.cCodTipMon = '2' THEN @nTipCambio 
									ELSE 1 
								END
						ELSE 0 
					END),
	SaldoVigente = (CASE 
							WHEN CRE.cEstCreCon = 'F' AND CRE.cCodRefina = 'N' 
								THEN CRE.nMonSalNor * 
									CASE 
										WHEN CRE.cCodTipMon = '2' THEN @nTipCambio 
										ELSE 1 
									END
							ELSE 0 
						END),
	SaldoVencido = (CASE 
						WHEN CRE.cEstCreCon = 'F' AND CRE.nMonSalVen > 0 
							 THEN CRE.nMonSalVen * 
								CASE 
									WHEN CRE.cCodTipMon = '2' THEN @nTipCambio 
									ElSE 1
								END
						ELSE 0 
					END),
	SaldoJudicial = (CASE 
						WHEN CRE.cEstCreCon = 'H' THEN CRE.nMonSalVen * 
								CASE 
									WHEN CRE.cCodTipMon = '2' THEN @nTipCambio 
									ELSE 1
								END
						ELSE 0 
					END),
	SaldoRefinanciado = (CASE 
							WHEN CRE.cEstCreCon = 'F' AND CRE.nMonSalNor > 0 
													  AND CRE.cCodRefina = 'S' 
								THEN CRE.nMonSalNor	* 
									CASE 
										WHEN CRE.cCodTipMon = '2' THEN @nTipCambio 
											ELSE 1
										END
							ELSE 0 
						 END),
	TEM = CRE.nTasintCom , PlazoCuotaEnDias = CRE.nNumDiaApr, 
	CuotasAprobadas = CRE.nNumCuoApr,
	DiasGracia = CRE.nNumDiaGra, 
	PlazoTotalEnDias = ((CRE.nNumDiaApr * CRE.nNumCuoApr) + CRE.nNumDiaGra),					
	CRE.cEstCreCon, DiasdeMora = CRE.nDiaAtrCre, 
	FechaDesembolso = LEFT(CAST(CRE.dFecDesCre AS DATE),10), 	
	CodigoAsesor = CRE.cCodUsuAna, CRE.cCodDesCre , CRE.cCodOficin, 
	CLI.cCodLinCre, CLI.cCondicCon
			
INTO #curTab01		-- DROP TABLE #curTab01						

FROM [KPYMCRECONVEN] CRE (NOLOCK)
	INNER JOIN [GENMCRECLI] CLI 
		ON CLI.cCodCtaCre = CRE.cCodCtaCre												
	INNER JOIN CMACHYOCLI.dbo.[CLIMCLIENTES] CLIM
		ON CLIM.cCodCliente = CLI.cCodCliente
WHERE CRE.cEstCreCon IN ('F','H') 		
ORDER BY YEAR(CRE.DFECDESCRE), MONTH (CRE.DFECDESCRE)

/*

SELECT * 
FROM #curTab01
ORDER BY SaldoRefinanciado DESC

*/

SELECT  
	--TOP 50
	cCodCtaCre, CodigoCliente, 
	SaldoVencido = MAX(SaldoVencido), 
	SaldoJudicial = MAX(SaldoJudicial)
	--SaldoRefinanciado =  MAX(SaldoRefinanciado)
INTO #curCliPri				-- DROP TABLE #curCliPri
FROM #curTab01
GROUP BY cCodCtaCre, CodigoCliente

SELECT  
	cCodCtaCre, CodigoCliente, 
	SaldoMoroso = (SaldoVencido + SaldoJudicial) 
	--SaldoRefinanciado
INTO #curCliPri01			-- DROP TABLE #curCliPri01
FROM #curCliPri


SELECT  
	TOP 10 cCodCtaCre, CodigoCliente, SaldoMoroso
INTO #curCliMor01
FROM #curCliPri01
ORDER BY SaldoMoroso DESC


/*
SELECT  
	TOP 50 cCodCtaCre, CodigoCliente, SaldoRefinanciado
INTO #curCliRef01			-- DROP TABLE #curCliRef01
FROM #curCliPri01
ORDER BY SaldoRefinanciado DESC
*/

/*
SELECT * FROM #curCliMor01
ORDER BY SaldoMoroso DESC
*/

/*
SELECT * FROM #curCliRef01
ORDER BY SaldoRefinanciado DESC
*/

/*
SELECT * FROM #curCliPri
SELECT * FROM #curTab01
*/

----------------------------------------------------------------------------------------------------------------------

SELECT  
	A.CodigoCliente, NroDocumento = ISNULL(CLIM.cNroDocIde, CLIM.cNroDocTri), 
	CodigoSBS = ISNULL(CLIM.cCodSbs,''),
	NombreCliente = CLIM.cNomCliente, TipoPersona = PC.cDesClaPer, 
	CodigoCredito = A.cCodCtaCre, CodigoSolicitud = A.cCodSolCre, 
	A.MontoDesembolso, A.Moneda, 
	A.MontoDesembolsoSoles, 
	A.SaldoCapital, A.SaldoVigente, A.SaldoVencido, A.SaldoJudicial, A.SaldoRefinanciado,
	B.SaldoMoroso,
	A.TEM, A.PlazoCuotaEnDias, A.CuotasAprobadas, A.DiasGracia, A.PlazoTotalEnDias,
	EstadoCredito =
				 CASE A.cEstCreCon
					WHEN 'G' THEN 'CANCELADO' 
					ELSE D.cDesConCre
				 END,
	A.DiasdeMora, A.FechaDesembolso, 
	DestinoCredito = ISNULL(D2.cDescriDes,'NO REGISTRA'), 	
	TipoCredito = STC.cDesTipCre, SubTipoCredito = STC.cDesSubTip, 
	ProductoCrediticio = STC.cDesProCre, 
	SubProductoCrediticio = STC.cDesSubcRE, A.CodigoAsesor, 
	NombreAsesor = SP.cNomPerson, 
	CodOficina = A.cCodOficin, Oficina = O.cDesOficin, Zona = ZON.cAbrZona
INTO #curCliMor02					-- DROP TABLE #curCliMor02
FROM #curTab01 A	
	INNER JOIN #curCliMor01 B
		ON B.cCodCtaCre = A.cCodCtaCre
	INNER JOIN CMACHYOCLI.dbo.[CLIMCLIENTES] CLIM 
		ON CLIM.cCodCliente = A.CodigoCliente
	INNER JOIN [KPYTSUBTIPCRE] STC
		ON A.cCodTipCre = STC.cCodTipCre AND A.cCodProduc = STC.cCodProduc 
		AND A.cCodSubPro = STC.cCodSubPro AND STC.lEstado = '1'
	INNER JOIN [GENTOficinas] O 
		ON O.cCodOficin = A.cCodOficin AND O.lConEstado = '1'			
	INNER JOIN [Gentofizonas] GOZ
		ON GOZ.cCodOficin = O.cCodOficin AND GOZ.lEstZonOfi = '1'
	INNER JOIN [GentZonas] ZON
		ON ZON.nCodZona = GOZ.nCodZona	
	INNER JOIN [sipmpersonal] SP 
		ON SP.cCodPerson = A.CodigoAsesor	
	LEFT JOIN [KPYTConCredit] D
		ON D.cCondicCon = A.cCondicCon			 		
	LEFT join KPYTDesCreCon D2
		ON D2.cCodDesCre = A.cCodDesCre	
	LEFT JOIN GENTClaPersona PC
		ON PC.cCodClaPer = CLIM.cCodClaPer AND PC.lConEstado = 1
ORDER BY SaldoCapital DESC 

-- SELECT * FROM #curCliMor02

----------------------------------------------------------------------------------------------------------------------
/*
SELECT  
		A.CodigoCliente, NroDocumento = ISNULL(CLIM.cNroDocIde, CLIM.cNroDocTri), 
		CodigoSBS = ISNULL(CLIM.cCodSbs,''),
		NombreCliente = CLIM.cNomCliente, TipoPersona = PC.cDesClaPer, 
		CodigoCredito = A.cCodCtaCre, CodigoSolicitud = A.cCodSolCre, 
		A.MontoDesembolso, A.Moneda, 
		A.MontoDesembolsoSoles, 
		A.SaldoCapital, A.SaldoVigente, A.SaldoVencido, A.SaldoJudicial, 
		A.SaldoRefinanciado,
		A.TEM, A.PlazoCuotaEnDias, A.CuotasAprobadas, A.DiasGracia, A.PlazoTotalEnDias,
		EstadoCredito =
				 CASE A.cEstCreCon
					WHEN 'G' THEN 'CANCELADO' 
					ELSE D.cDesConCre
				 END,
		A.DiasdeMora, A.FechaDesembolso, 
		DestinoCredito = ISNULL(D2.cDescriDes,'NO REGISTRA'), 	
		TipoCredito = STC.cDesTipCre, SubTipoCredito = STC.cDesSubTip, 
		ProductoCrediticio = STC.cDesProCre, 
		SubProductoCrediticio = STC.cDesSubcRE, A.CodigoAsesor, 
		NombreAsesor = SP.cNomPerson, 
		CodOficina = A.cCodOficin, Oficina = O.cDesOficin, Zona = ZON.cAbrZona
INTO #curCliRef02						-- DROP TABLE #curCliRef02
FROM #curTab01 A
	INNER JOIN #curCliRef01 B
		ON B.cCodCtaCre = A.cCodCtaCre
	INNER JOIN CMACHYOCLI.dbo.[CLIMCLIENTES] CLIM 
		ON CLIM.cCodCliente = A.CodigoCliente
	INNER JOIN [KPYTSUBTIPCRE] STC
		ON A.cCodTipCre = STC.cCodTipCre AND A.cCodProduc = STC.cCodProduc 
		AND A.cCodSubPro = STC.cCodSubPro AND STC.lEstado = '1'
	INNER JOIN [GENTOficinas] O 
		ON O.cCodOficin = A.cCodOficin AND O.lConEstado = '1'			
	INNER JOIN [Gentofizonas] GOZ
		ON GOZ.cCodOficin = O.cCodOficin AND GOZ.lEstZonOfi = '1'
	INNER JOIN [GentZonas] ZON
		ON ZON.nCodZona = GOZ.nCodZona	
	INNER JOIN [sipmpersonal] SP 
		ON SP.cCodPerson = A.CodigoAsesor	
	LEFT JOIN [KPYTConCredit] D
		ON D.cCondicCon = A.cCondicCon			 		
	LEFT join KPYTDesCreCon D2
		ON D2.cCodDesCre = A.cCodDesCre	
	LEFT JOIN GENTClaPersona PC
		ON PC.cCodClaPer = CLIM.cCodClaPer AND PC.lConEstado = 1
ORDER BY A.SaldoRefinanciado DESC 
*/
-- SELECT * FROM #curCliRef02

----------------------------------------------------------------------------------------------------------------------

--====== 02 CALIFICACION SBS #curCliMor02 =======================

SELECT   A.CCODSBS, A.CMESPRO, A.NCANENT, A.CCLAFIN 
INTO #curSBS00			-- DROP TABLE #curSBS00 
FROM CRICMACHYO_DIARIO.dbo.urirccmae A
	INNER JOIN #curCliMor02 B
	--INNER JOIN #curCliRef02 B
		ON B.CodigoSBS = A.CCODSBS
ORDER BY A.CCODSBS 

CREATE NONCLUSTERED INDEX #curSBS00_CCODSBS_IXN ON #curSBS00 (CCODSBS)

SELECT DISTINCT  A.CCODSBS, A.CMESPRO, A.NCANENT, A.CCLAFIN
INTO #curSBS01		-- DROP TABLE #curSBS01
FROM #curSBS00 A

CREATE NONCLUSTERED INDEX #curSBS01_CCODSBS_IXN ON #curSBS01 (CCODSBS)

SELECT  A.CCODSBS, A.CMESPRO, NumEnt = A.NCANENT, A.CCLAFIN, 
		Calif = CASE A.CCLAFIN 
					WHEN 0 THEN 'NORMAL'					
					WHEN 1 THEN 'CPP'
					WHEN 2 THEN 'DEFICIENTE'
					WHEN 3 THEN 'DUDOSO'
					WHEN 4 THEN 'PERDIDA'
					WHEN 8 THEN 'NORMAL'
				ELSE 'NO REGISTRA' END 											 					
INTO #curSBS02		-- DROP TABLE #curSBS02
FROM #curSBS01 A	
ORDER BY A.CCODSBS

-- SELECT * FROM #curSBS02 B
-- SELECT * FROM #curCliRef02

--=======================================================================

SELECT  
	A.* , NumEnt = ISNULL(B.NumEnt,''), CCLAFIN = ISNULL(B.CCLAFIN,''), 
	Calificacion = ISNULL(B.Calif,'NO REGISTRA')
INTO #curCliMor03
FROM #curCliMor02 A
--INTO #curCliRef03
--FROM #curCliRef02 A
	LEFT JOIN #curSBS02 B
		ON A.CodigoSBS =  B.CCODSBS
ORDER BY A.CodigoCliente

-- SELECT * FROM #curCliMor03

--====== 03 CALIFICACION SBS #curCliMor02 =======================

SELECT   A.CCODSBS, A.CMESPRO, A.NCANENT, A.CCLAFIN 
INTO #curRSBS00		-- DROP TABLE #curRSBS00 
FROM CRICMACHYO_DIARIO.dbo.urirccmae A
	--INNER JOIN #curCliRef02 B
	INNER JOIN #curCliMor02 B
		ON B.CodigoSBS = A.CCODSBS
ORDER BY A.CCODSBS 

CREATE NONCLUSTERED INDEX #curRSBS00_CCODSBS_IXN ON #curRSBS00 (CCODSBS)

SELECT DISTINCT  A.CCODSBS, A.CMESPRO, A.NCANENT, A.CCLAFIN
INTO #curRSBS01		-- DROP TABLE #curSBS01
FROM #curRSBS00 A

CREATE NONCLUSTERED INDEX #curRSBS01_CCODSBS_IXN ON #curRSBS01 (CCODSBS)

SELECT  A.CCODSBS, A.CMESPRO, NumEnt = A.NCANENT, A.CCLAFIN, 
		Calif = CASE A.CCLAFIN 
					WHEN 0 THEN 'NORMAL'					
					WHEN 1 THEN 'CPP'
					WHEN 2 THEN 'DEFICIENTE'
					WHEN 3 THEN 'DUDOSO'
					WHEN 4 THEN 'PERDIDA'
					WHEN 8 THEN 'NORMAL'
					ELSE 'NO REGISTRA' END 											 					
INTO #curRSBS02		-- DROP TABLE #curSBS02
FROM #curRSBS01 A	
ORDER BY A.CCODSBS

-- SELECT * FROM #curRSBS02 B
--=======================================================================

SELECT  
	A.* , NumEnt = ISNULL(B.NumEnt,''), CCLAFIN = ISNULL(B.CCLAFIN,''), 
	Calificacion = ISNULL(B.Calif,'NO REGISTRA')
--INTO #curCliRef03			-- DROP TABLE #curCliRef03
--FROM #curCliRef02 A
INTO #curCliMor03			-- DROP TABLE #curCliMor03
FROM #curCliMor02 A
	LEFT JOIN #curRSBS02 B
		ON A.CodigoSBS =  B.CCODSBS
ORDER BY A.CodigoCliente

SELECT * FROM #curCliMor03
ORDER BY SaldoMoroso DESC

/*
SELECT * FROM #curCliRef03
ORDER BY SaldoRefinanciado DESC
*/

DROP TABLE #curTab01
DROP TABLE #curCliPri
DROP TABLE #curCliPri01
DROP TABLE #curCliMor01
DROP TABLE #curCliMor02
DROP TABLE #curCliMor03
DROP TABLE #curCliRef01
DROP TABLE #curCliRef02
DROP TABLE #curCliRef03

DROP TABLE #curRSBS00
DROP TABLE #curRSBS02
DROP TABLE #curRSBS01

DROP TABLE #curSBS02
DROP TABLE #curSBS01 
DROP TABLE #curSBS00
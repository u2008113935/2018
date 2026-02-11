

SET LANGUAGE spanish;
		
DECLARE @nTipCambio MONEY,	@dFecTipCam DATE					
SET @nTipCambio = (
SELECT nTipCamFij
FROM GENTTipCambio
WHERE LEFT(CAST(dFecTipCam AS DATE),10) ='2018-12-01')								
					

SELECT	
	Anio = YEAR(CRE.DFECDESCRE), Mes = MONTH (CRE.DFECDESCRE), 
	NombreMes = DATENAME(MONTH, CRE.DFECDESCRE), 
	NroDocumento =  ISNULL(CLIM.cNroDocIde,CLIM.cNroDocTri), 
	CodigoCliente = CLI.cCodCliente, 
	NombreCliente = CLIM.cNomCliente, 		
	CodigoCredito = CRE.cCodCtaCre, MontoDesembolso = CRE.nMonCapDes
	,Moneda = CASE cre.cCodTipMon
				WHEN '1' THEN 'SOLES'
				WHEN '2' THEN 'DOLARES'
	     	  END 
	,TipoCambio = @nTipCambio
	,MontoDesembolsoSoles =	CASE cre.cCodTipMon
									WHEN '1' THEN CRE.nMonCapDes
									WHEN '2' THEN @nTipCambio * CRE.nMonCapDes
									END		
	,MontoDesembSolesInteres = 
	CASE cre.cCodTipMon
		WHEN '1' THEN CRE.nMonCapDes + CRE.nMonIntPro
		WHEN '2' THEN @nTipCambio * CRE.nMonCapDes + CRE.nMonIntPro * @nTipCambio
	END							
	,SaldoCapital = (CASE WHEN CRE.cEstCreCon IN ('F', 'H')
					THEN (CRE.nMonCapDes - CRE.nMonCapPag) 
						* CASE WHEN CRE.cCodTipMon = '2' 
								THEN @nTipCambio ELSE 1 END
								ELSE 0 END)				
	,SaldoVencido = (CASE WHEN CRE.cEstCreCon = 'F' and CRE.nMonSalVen > 0
								THEN CRE.nMonSalVen * CASE WHEN CRE.cCodTipMon = '2' 
								THEN @nTipCambio ElSE 1 END
									ELSE 0 END)
	,SaldoJudicial = (CASE WHEN CRE.cEstCreCon = 'H' THEN CRE.nMonSalVen 
									* CASE WHEN CRE.cCodTipMon = '2'
								THEN @nTipCambio ELSE 1 END
								ELSE 0 END)
	,SaldoRefinanciado = (CASE WHEN CRE.cEstCreCon = 'F' AND CRE.nMonSalNor > 0 
									AND CRE.cCodRefina = 'S'
								THEN CRE.nMonSalNor	* CASE WHEN CRE.cCodTipMon = '2' 
								THEN @nTipCambio ELSE 1 END
								ELSE 0 END)									
	,FechaDesembolso	=	LEFT(CAST(CRE.dFecDesCre AS DATE),10) 
	,CRE.cCodTipMon 
	,TipoMoneda			=
	CASE CRE.cCodTipMon
			WHEN '1' THEN 'SOLES'
			WHEN '2' THEN 'DOLARES'
	END 	
	,CRE.cEstCreCon
	,D.cCondicCon
	,EstadoCredito			=
	 CASE CRE.cEstCreCon
		WHEN 'G' THEN 'CANCELADO' 
		ELSE D.cDesConCre
	 END					
	,TipoCredito = STC.cDesTipCre, ProductoCredito = STC.cDesProCre, 
	SubProductoCredito = STC.cDesSubCre
	,DestinoCredito = ISNULL(D2.cDescriDes,'NO REGISTRA')	
	,TEM = CRE.nTasintCom, CuotasAprobadas	= CRE.nNumCuoApr	
	,CodigoAsesor = CRE.cCodUsuAna, NombreAsesor =	SP.cNomPerson 	
	,Oficina = O.cDesOficin	, Zona = ZON.cDesZona , ZonaNombre = ZON.cAbrZona
	,CRE.nDiaAtrCre

INTO #curCartera			-- DROP TABLE #curCartera

FROM [KPYMCRECONVEN] CRE (NOLOCK)		
	INNER JOIN [GENMCRECLI] CLI 
		ON CLI.cCodCtaCre = CRE.cCodCtaCre
	--INNER JOIN CMACHYOCLI_MANIANA.dbo.[CLIMCLIENTES] CLIM 
	INNER JOIN CMACHYOCLI.dbo.[CLIMCLIENTES] CLIM 
		ON CLIM.cCodCliente = CLI.cCodCliente
	--LEFT JOIN CMACHYOCLI_MANIANA.dbo.CLIMPERNAT P				
	LEFT JOIN CMACHYOCLI.dbo.CLIMPERNAT P				
		ON P.cCodCliente = CLIM.CCODCLIENTE 	
	INNER JOIN [KPYTSUBTIPCRE] STC
		ON CRE.cCodTipCre = STC.cCodTipCre 
		AND CRE.cCodProduc = STC.cCodProduc 
		AND CRE.cCodSubPro = STC.cCodSubPro 
		AND STC.lEstado = '1'
	INNER JOIN KPYTEstCreCon EC 
		ON EC.cEstCreCon = CRE.cEstCreCon
	INNER JOIN [GENTOficinas] O 
		ON O.cCodOficin = CRE.cCodOficin 
		AND O.lConEstado = '1'			
	INNER JOIN [Gentofizonas] GOZ
		ON GOZ.cCodOficin = O.cCodOficin 
		AND GOZ.lEstZonOfi = '1'
	INNER JOIN [GentZonas] ZON
		ON ZON.nCodZona = GOZ.nCodZona	
	INNER JOIN [sipmpersonal] SP 
		ON SP.cCodPerson = CRE.cCodUsuAna			 
	LEFT JOIN [KPYTConCredit] D
		ON D.cCondicCon = CLI.cCondicCon			 														
	LEFT JOIN KPYTDesCreCon D2 
		ON D2.cCodDesCre = CRE.cCodDesCre												
	
WHERE CRE.cEstCreCon = 'F'
	--AND ZON.nCodZona = '12'  -- ZONA XII CENTRO NORTE
	AND ZON.nCodZona = '2'  -- CENTRO
	AND O.cCodOficin = '035'
	--AND ZON.nCodZona = '1' -- ZONA V-LIMA ESTE
	--AND ZON.nCodZona = '2' -- ZONA I-CENTRO
	--AND ZON.nCodZona = '3' -- ZONA III-SELVA ORIENTE
	--AND ZON.nCodZona = '4' -- ZONA VI-LIMA NORTE
	--AND ZON.nCodZona = '5' -- ZONA II-SELVA CENTRO
	--AND ZON.nCodZona = '6' -- ZONA IV-CENTRO SUR
	--AND ZON.nCodZona = '7' -- ZONA VII-SUR
	--AND ZON.nCodZona = '8' -- ZONA VIII-SUR CHICO
	--AND ZON.nCodZona = '9' -- ZONA IX-NORTE CHICO
	--AND ZON.nCodZona = '10'-- ZONA X-NORTE ORIENTE	
    --AND ZON.nCodZona = '1' -- LIMA SUR	
	--AND ZON.nCodZona = '2' -- ZONA CENTRO
	--AND ZON.nCodZona = '3' -- ZONA CENTRO ORIENTE
	--AND ZON.nCodZona = '4' -- ZONA LIMA NORTE
	--AND ZON.nCodZona = '5' -- ZONA SELVA CENTRAL
	--AND ZON.nCodZona = '6' -- ZONA CENTRO SUR
	--AND ZON.nCodZona = '7' -- ZONA SUR	
	--AND CRE.cCodUsuAna IN ('KCAROE','JROMER')		 		
	--AND CRE.cCodOficin IN ('038','074','039','056','116','023','083','034')

	/*
	AND D.cCondicCon IN ('01','04')		
	AND (STC.cDesTipCre LIKE '%MEDIANA%EMPRESA%'
			OR STC.cDesTipCre LIKE '%CORP%' OR STC.cDesTipCre LIKE '%EMP%SIST%')																												
	*/
ORDER BY YEAR(CRE.DFECDESCRE), MONTH (CRE.DFECDESCRE), CRE.cCodCtaCre

/*
	SELECT * FROM [GentZonas] ZON
	SELECT * FROM #curCartera
	
	SELECT *
	FROM GENMCreCli 
	WHERE cCodCtaCre = '107002101008500278' 

	SELECT * FROM #curCartera

	SELECT * FROM [GENTOficinas]
	WHERE cDesOficin LIKE '%REAL%CAJA%'


*/

SELECT cCodCtaCre, cCodUltPla 
INTO #curPlanActual                -- DROP TABLE #curPlanActual
FROM GENMCreCli 
WHERE cCodCtaCre IN (SELECT CodigoCredito FROM #curCartera) 

/*

	SELECT * 
	FROM [KPYDPLANPAGCRE]
	WHERE cCodCtaCre = '107001101019709749' --AND dFecPagCuo IS NULL
	ORDER BY cCodPlaPag, cNumCuoPla

*/

-------------------------------------------------------------------------------------------------------------------------		
					
SELECT  
	TOP 1 
	Anio = YEAR(dFecVenPag), Mes = MONTH(dFecVenPag), 
	NombreMes = DATENAME(MONTH,dFecVenPag),
	cCodCtaCre, cCodPlaPag, cNumCuoPla, 
	dFecVenPag = LEFT(CAST(dFecVenPag AS DATE),10), cCodEstCuo,
	--AmortizacionCapital = SUM(nMonCapPro)
	nMonCapPro
INTO #curAmortizaciones					-- DROP TABLE #curAmortizaciones
FROM [KPYDPLANPAGCRE]
WHERE 
	--cCodCtaCre IN (SELECT TOP 1 cCodCtaCre FROM #curPlanActual)
	--AND cCodPlaPag IN (SELECT TOP 1 cCodUltPla FROM #curPlanActual)
	cCodEstCuo = 'E'
	AND YEAR(dFecVenPag) = '2018'
	AND MONTH(dFecVenPag) = '10'	
	AND LEFT(CAST(dFecVenPag AS DATE),10) >= '2018-10-01'
	--AND dFecPagCuo IS NULL
--GROUP BY cCodCtaCre, dFecVenPag 
ORDER BY cCodCtaCre, YEAR(dFecVenPag), MONTH(dFecVenPag)

DELETE FROM #curAmortizaciones

-- DROP TABLE #curAmortizaciones


/*
	SELECT * FROM #curPlanActual
	SELECT * FROM #curAmortizaciones
	SELECT * FROM #curCartera
*/

CREATE NONCLUSTERED INDEX #curPlanActual_cCodCtaCre_IXN ON #curPlanActual(cCodCtaCre)
CREATE NONCLUSTERED INDEX #curPlanActual_cCodUltPla_IXN ON #curPlanActual(cCodUltPla)
CREATE NONCLUSTERED INDEX #curAmortizaciones_cCodCtaCre_IXN ON #curAmortizaciones(cCodCtaCre)
CREATE NONCLUSTERED INDEX #curCartera_CodigoCliente_IXN ON #curCartera(CodigoCliente)

-------------------------------------------------------------------------------------------------------

DECLARE @cCodUltPla CHAR(3), @cCodCtaCre CHAR(18)			  		
			
DECLARE cCursor41 CURSOR FOR	
		
	SELECT cCodCtaCre, cCodUltPla FROM #curPlanActual				

OPEN cCursor41
FETCH cCursor41 INTO @cCodCtaCre, @cCodUltPla
WHILE (@@FETCH_STATUS=0)
BEGIN	

	INSERT INTO #curAmortizaciones
	SELECT  
		Anio = YEAR(dFecVenPag), Mes = MONTH(dFecVenPag), 
		NombreMes = DATENAME(MONTH,dFecVenPag),
		cCodCtaCre, cCodPlaPag, cNumCuoPla, 
		dFecVenPag = LEFT(CAST(dFecVenPag AS DATE),10), cCodEstCuo,
		AmortizacionCapital = SUM(nMonCapPro)			
	FROM [KPYDPLANPAGCRE]
	WHERE cCodCtaCre = @cCodCtaCre
		AND cCodPlaPag = @cCodUltPla
		AND cCodEstCuo = 'E'
		AND YEAR(dFecVenPag) = '2018'
		AND MONTH(dFecVenPag) = '12'	
		AND LEFT(CAST(dFecVenPag AS DATE),10) >= '2018-12-01'
		--AND dFecPagCuo IS NULL
	GROUP BY cCodCtaCre, dFecVenPag ,  cCodPlaPag, cNumCuoPla, cCodEstCuo
	ORDER BY cCodCtaCre, YEAR(dFecVenPag), MONTH(dFecVenPag)																	

FETCH cCursor41 INTO @cCodCtaCre, @cCodUltPla
END
CLOSE cCursor41
DEALLOCATE cCursor41

-------------------------------------------------------------------------------------------------------

/*

SELECT * FROM #curAmortizaciones
WHERE cCodCtaCre = '107002101008500278'

SELECT COUNT(DISTINCT cCodCtaCre) FROM #curAmortizaciones  -- 133

SELECT COUNT(DISTINCT CodigoCredito) FROM #curCartera -- 133

SELECT * 
FROM [KPYDPLANPAGCRE]
WHERE cCodCtaCre = '107002101008500278' --AND dFecPagCuo IS NULL
ORDER BY cCodPlaPag, cNumCuoPla

*/

/*

SELECT A.* FROM #curCartera A

SELECT cCondicCon, EstadoCredito
FROM #curCartera 
GROUP BY cCondicCon, EstadoCredito

SELECT B.* FROM #curAmortizaciones B


*/

/*
SELECT * FROM #curCartera 

SELECT 
	Zona, ZonaNombre
FROM #curCartera 
GROUP BY Zona, ZonaNombre
*/

SELECT  
	A.NroDocumento, A.CodigoCliente, A.NombreCliente, A.CodigoCredito, 
	A.MontoDesembolso, A.Moneda, 
	A.cCodTipMon, 
	A.TipoCambio, A.MontoDesembolsoSoles, A.MontoDesembSolesInteres, 
	A.SaldoCapital, A.SaldoVencido, 
	A.SaldoJudicial, 
	A.SaldoRefinanciado, A.FechaDesembolso, 		
	A.EstadoCredito, A.TipoCredito, A.ProductoCredito, 
	A.SubProductoCredito, 
	A.DestinoCredito, A.TEM, A.CuotasAprobadas, A.CodigoAsesor, A.NombreAsesor, 
	A.Oficina, A.Zona, A.ZonaNombre,
	AnioProgramado = B.Anio, MesProgramado = B.Mes, NombreMesProgramado = B.NombreMes, 
	NumeroCuotaProgramada = B.cNumCuoPla , FechaVencimientoPago = B.dFecVenPag, 
	MontoCapitalProgramado =  B.nMonCapPro ,		
	MontoCapitalProgramadoSoles =  CASE A.cCodTipMon 
										WHEN '1' THEN B.nMonCapPro
										WHEN '2' THEN B.nMonCapPro * A.TipoCambio
									END
	,DiaAtraso = nDiaAtrCre
INTO #curCartera01				-- DROP TABLE #curCartera01
FROM #curCartera A	
	INNER JOIN #curAmortizaciones B
		ON B.cCodCtaCre = A.CodigoCredito
WHERE -- CodigoAsesor = 'JROMER' -- 'KCAROE' -- 
	cCondicCon IN ('01','04')
	/*
	AND B.Anio = 2018
	AND B.Mes = 1
	AND B.dFecVenPag >= '2018-01-04'
	*/
	--AND A.ZonaNombre = 'CENTRO' --'ZONA CENTRO'
	--AND (A.TipoCredito LIKE '%MEDIANA%EMPRESA%'
	--OR A.TipoCredito LIKE '%CORP%' OR A.TipoCredito LIKE '%EMP%SIST%')
ORDER BY B.dFecVenPag --A.Anio, A.Mes

--============================================================================

SELECT * FROM #curCartera01
ORDER BY FechaVencimientoPago



/*
CodigoAsesor
SHURTA

CodigoAsesor
GAYALA

SELECT 
	MontoCapitalProgramadoSoles = SUM(MontoCapitalProgramadoSoles)
FROM #curCartera01

*/

/*
SELECT 
	CodigoAsesor,
	TipoCredito, SubProductoCredito, 
	MontoCapitalProgramadoSoles = SUM(MontoCapitalProgramadoSoles)
FROM #curCartera01
WHERE CodigoAsesor IN ('SHURTA','GAYALA')
GROUP BY TipoCredito, SubProductoCredito, CodigoAsesor
ORDER BY CodigoAsesor, TipoCredito, SubProductoCredito 


SELECT 
	TipoCredito,
	MontoCapitalProgramadoSoles = SUM(MontoCapitalProgramadoSoles)
FROM #curCartera01
GROUP BY TipoCredito
ORDER BY TipoCredito


SELECT 
	Zona, ZonaNombre,
	MontoCapitalProgramadoSoles = SUM(MontoCapitalProgramadoSoles)
FROM #curCartera01
GROUP BY Zona, ZonaNombre
ORDER BY Zona, ZonaNombre


SELECT 
	FechaVencimientoPago,
	MontoCapitalProgramadoSoles = SUM(MontoCapitalProgramadoSoles)
FROM #curCartera01
--WHERE ZonaNombre = 'CENTRO'
GROUP BY FechaVencimientoPago
ORDER BY FechaVencimientoPago

--==================================================================

SELECT 
	Zona, ZonaNombre,
	MontoCapitalProgramadoSoles = SUM(MontoCapitalProgramadoSoles)
FROM #curCartera01
WHERE ZonaNombre = 'CENTRO'
GROUP BY Zona, ZonaNombre
ORDER BY Zona, ZonaNombre


SELECT 
	Zona, ZonaNombre, TipoCredito,
	MontoCapitalProgramadoSoles = SUM(MontoCapitalProgramadoSoles)
FROM #curCartera01
WHERE ZonaNombre = 'CENTRO'
GROUP BY Zona, ZonaNombre, TipoCredito
ORDER BY Zona, ZonaNombre, TipoCredito

/*
SELECT 
	Zona, ZonaNombre, TipoCredito, SubProductoCredito,
	MontoCapitalProgramadoSoles = SUM(MontoCapitalProgramadoSoles)
FROM #curCartera01
--WHERE ZonaNombre = 'CENTRO'
GROUP BY Zona, ZonaNombre, TipoCredito, SubProductoCredito
ORDER BY Zona, ZonaNombre, TipoCredito, SubProductoCredito
*/

SELECT 
	Zona, ZonaNombre, Oficina,
	MontoCapitalProgramadoSoles = SUM(MontoCapitalProgramadoSoles)
FROM #curCartera01
--WHERE ZonaNombre = 'CENTRO'
GROUP BY Zona, ZonaNombre, Oficina
ORDER BY Zona, ZonaNombre, Oficina


SELECT 
	Zona, ZonaNombre, FechaVencimientoPago,
	MontoCapitalProgramadoSoles = SUM(MontoCapitalProgramadoSoles)
FROM #curCartera01
--WHERE ZonaNombre = 'CENTRO'
GROUP BY Zona, ZonaNombre, FechaVencimientoPago
ORDER BY Zona, ZonaNombre, FechaVencimientoPago


SELECT * FROM #curCartera01

SELECT 
	Zona, ZonaNombre, Oficina, NombreAsesor, CodigoAsesor,
	MontoCapitalProgramadoSoles = SUM(MontoCapitalProgramadoSoles)
FROM #curCartera01
--WHERE ZonaNombre = 'CENTRO'
GROUP BY Zona, ZonaNombre, Oficina, NombreAsesor, CodigoAsesor
ORDER BY Zona, ZonaNombre, Oficina, CodigoAsesor

*/

--/*	
	
	DROP TABLE #curCartera01
	DROP TABLE #curCartera
	DROP TABLE #curAmortizaciones
	DROP TABLE #curPlanActual

--*/


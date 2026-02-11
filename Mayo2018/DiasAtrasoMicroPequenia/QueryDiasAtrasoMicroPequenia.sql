

SET LANGUAGE spanish;
		
DECLARE @nTipCambio MONEY,	@dFecTipCam DATE					
SET @nTipCambio = (
SELECT nTipCamFij
FROM GENTTipCambio
WHERE LEFT(CAST(dFecTipCam AS DATE),10) ='2018-04-01')	

SELECT 
	NroDocumento =  ISNULL(CLIM.cNroDocIde,CLIM.cNroDocTri), 
	CodigoCliente = CLI.cCodCliente, 
	NombreCliente = CLIM.cNomCliente, 		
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
	CRE.dFecDesCre,
	FechaDesembolso	= LEFT(CAST(CRE.dFecDesCre AS DATE),10) , CRE.cCodTipMon ,
	TipoMoneda =
			CASE CRE.cCodTipMon
					WHEN '1' THEN 'SOLES'
					WHEN '2' THEN 'DOLARES'
			END ,	
	CRE.cEstCreCon , D.cCondicCon ,
	EstadoCredito =
			 CASE CRE.cEstCreCon
				WHEN 'G' THEN 'CANCELADO' 
				ELSE D.cDesConCre
			 END ,
	CRE.cCodTipCre, CRE.cCodProduc, CRE.cCodSubPro,
	TipoCredito = STC.cDesTipCre, ProductoCredito = STC.cDesProCre, 
	SubProductoCredito = STC.cDesSubCre ,	
	TEM = CRE.nTasintCom, CuotasAprobadas	= CRE.nNumCuoApr ,	
	CodigoAsesor = CRE.cCodUsuAna, NombreAsesor =	SP.cNomPerson , 	
	Oficina = O.cDesOficin, Zona = ZON.cDesZona, ZonaDet = ZON.cAbrZona		

INTO #curTab00					-- DROP TABLE #curTab00

FROM KPYMCRECONVEN CRE
	INNER JOIN [GENMCRECLI] CLI 
		ON CLI.cCodCtaCre = CRE.cCodCtaCre
	INNER JOIN CMACHYOCLI.dbo.[CLIMCLIENTES] CLIM 
		ON CLIM.cCodCliente = CLI.cCodCliente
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
	
WHERE	
	CRE.cEstCreCon IN ('F','H')	
	AND CRE.cCodTipCre IN ('02','13')
	

SELECT * FROM #curTab00

CREATE NONCLUSTERED INDEX #curTab00_CodigoCredito_IXN ON #curTab00(CodigoCredito)

--====================================================================================

-- PROMEDIO DIAS ATRASO

-- SELECT * FROM #curTab02 B

SELECT  B.CodigoCredito, A.cCodUltPla
INTO #curPlanActual				-- DROP TABLE #curPlanActual
FROM GENMCreCli A
	INNER JOIN #curTab00 B
		ON B.CodigoCredito = A.cCodCtaCre

CREATE NONCLUSTERED INDEX #curPlanActual_CodigoCredito_IXN ON #curPlanActual(CodigoCredito)
CREATE NONCLUSTERED INDEX #curPlanActual_cCodUltPla_IXN ON #curPlanActual(cCodUltPla)

--======================================================================================

-- SELECT TOP 10 * FROM KPYDPLANPAGCRE

SELECT  
	Anio = YEAR(B.dFecPagCuo), Mes = MONTH (B.dFecPagCuo), 
	NombreMes = DATENAME(MONTH, B.dFecPagCuo),
	A.cCodCtaCre, T.CodigoCredito, T.cCodUltPla, 
	cCodPlaPag, cNumCuoPla =  CAST(cNumCuoPla AS INT), 
	nDiaAtrCuo = 
				ISNULL(
				CASE WHEN C.cEstCreCon = 'F' THEN  B.nDiaAtrCuo   
					  ELSE D.nDiaAtrIni + D.nNumDiaAtr   
				END,0),  
	CapitalPagado = B.nMonCapPag, 
	InteresPagado = B.nMonIntPag, 
	MoraPagada = B.nMonMorPag, 
	GastoPagado = B.nMonGasPag,
	Cuotas = (B.nMonCapPag + B.nMonIntPag + B.nMonMorPag + B.nMonGasPag) ,			
	cCodEstCuo,  dFecVenPag = LEFT(CAST(dFecVenPag AS DATE),10),  
	dFecPagCuo = LEFT(CAST(dFecPagCuo AS DATE),10),  
	DiasAtrasoPagos =	
	CASE WHEN C.cCodJudici = 'S' THEN 
			CASE WHEN B.cNumCuoPla = '001' THEN 
				ISNULL(D.nDiaAtrIni,0) + ISNULL(D.nNumDiaAtr,0)
			ELSE B.nDiaVenCuo 
			END 
		ELSE B.nDiaVenCuo  
	END 
	
INTO #curPlanPagos00			-- DROP TABLE #curPlanPagos00

FROM GENMCRECLI  A  
	INNER JOIN KPYDPLANPAGCRE  B  
		ON A.CCODCTACRE = B.CCODCTACRE      
		AND A.CCODULTPLA = B.CCODPLAPAG   	
	INNER JOIN KPYMCRECONVEN C  
		ON A.CCODCTACRE = C.CCODCTACRE    	
	LEFT JOIN KJUMCREJUDICI D  
		ON C.CCODCTACRE = D.CCODCTACRE   		
	INNER JOIN #curPlanActual T
		ON T.CodigoCredito = A.CCODCTACRE
WHERE 
	B.cCodEstPla <> 'X'
	AND B.cCodEstCuo = 'P'	
ORDER BY A.cCodCtaCre

-- (3,359,605 row(s) affected)

CREATE NONCLUSTERED INDEX #curPlanPagos00_cCodCtaCre_IXN ON #curPlanPagos00(cCodCtaCre)
CREATE NONCLUSTERED INDEX #curPlanPagos00_CodigoCredito_IXN ON #curPlanPagos00(CodigoCredito)

/*
SELECT * FROM KPYDPLANPAGCRE    		
WHERE CCODCTACRE = '107002101011827818' --'107012101005435043'
*/

-- SELECT * FROM #curPlanPagos00

/*
SELECT 
	*--, FechaAmpliacion, dFecPagCuo  
FROM #curPlanPagos00
WHERE cCtaCreAnt = '107012101005435043'	 	
	--AND YEAR(dFecPagCuo) <= YEAR(FechaAmpliacion)
	--AND MONTH(dFecPagCuo) <= MONTH(FechaAmpliacion)
ORDER BY dFecPagCuo
*/

SELECT 	
	Anio, Mes, NombreMes, cCodCtaCre, cNumCuoPla, dFecPagCuo, DiasAtrasoPagos
INTO #curPlanPagos01			-- DROP TABLE #curPlanPagos01
FROM #curPlanPagos00
ORDER BY dFecPagCuo


CREATE NONCLUSTERED INDEX #curPlanPagos01_cCodCtaCre_IXN ON #curPlanPagos01 (cCodCtaCre)
CREATE NONCLUSTERED INDEX #curPlanPagos01_DiasAtrasoPagos_IXN ON #curPlanPagos01 (DiasAtrasoPagos)

--====== PROMEDIO DE DIAS DE ATRASO ANTES DE LA AMPLIACION =====
SELECT * FROM #curPlanPagos01 ORDER BY cCodCtaCre

SELECT 
	cCodCtaCre, ProAtr = AVG(DiasAtrasoPagos)
INTO #curPlanPagos02
FROM #curPlanPagos01
GROUP BY cCodCtaCre

CREATE NONCLUSTERED INDEX #curPlanPagos02_cCodCtaCre_IXN ON #curPlanPagos02 (cCodCtaCre)
CREATE NONCLUSTERED INDEX #curPlanPagos02_ProAtr_IXN ON #curPlanPagos02 (ProAtr)


SELECT * FROM #curPlanPagos02
ORDER BY cCodCtaCre
-- (152,466 row(s) affected)


SELECT * FROM #curTab00
-- (179,622 row(s) affected)


SELECT 
	A.* ,
	B.ProAtr
FROM #curTab00 A
	INNER JOIN #curPlanPagos02 B
		ON B.cCodCtaCre = A.CodigoCredito
WHERE ProAtr <= 3
	AND SubProductoCredito NOT IN ('AGROPECUARIO')
ORDER BY A.CodigoCredito
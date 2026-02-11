

CREATE TABLE #curTab00 (cCodCli CHAR(12))

INSERT INTO #curTab00 VALUES ('107040133699')
INSERT INTO #curTab00 VALUES ('107025186380')
INSERT INTO #curTab00 VALUES ('107016429117')
INSERT INTO #curTab00 VALUES ('107021136639')
INSERT INTO #curTab00 VALUES ('107021193443')
INSERT INTO #curTab00 VALUES ('107017736029')
INSERT INTO #curTab00 VALUES ('107011641956')
INSERT INTO #curTab00 VALUES ('107012862693')
INSERT INTO #curTab00 VALUES ('107013337437')
INSERT INTO #curTab00 VALUES ('107014480200')
INSERT INTO #curTab00 VALUES ('107026853760')
INSERT INTO #curTab00 VALUES ('107019769612')
INSERT INTO #curTab00 VALUES ('107019324905')
INSERT INTO #curTab00 VALUES ('107010667130')
INSERT INTO #curTab00 VALUES ('107012183257')
INSERT INTO #curTab00 VALUES ('107015940055')
INSERT INTO #curTab00 VALUES ('107011110830')
INSERT INTO #curTab00 VALUES ('107011845028')
INSERT INTO #curTab00 VALUES ('107015227372')
INSERT INTO #curTab00 VALUES ('107010887837')
INSERT INTO #curTab00 VALUES ('107012695619')
INSERT INTO #curTab00 VALUES ('107025389693')
INSERT INTO #curTab00 VALUES ('107021734800')
INSERT INTO #curTab00 VALUES ('107011750915')
INSERT INTO #curTab00 VALUES ('107018858854')
INSERT INTO #curTab00 VALUES ('107026062494')
INSERT INTO #curTab00 VALUES ('107025323549')
INSERT INTO #curTab00 VALUES ('107014989297')
INSERT INTO #curTab00 VALUES ('107023604835')
INSERT INTO #curTab00 VALUES ('107024326220')
INSERT INTO #curTab00 VALUES ('107011023234')
INSERT INTO #curTab00 VALUES ('107014450511')
INSERT INTO #curTab00 VALUES ('107013810082')
INSERT INTO #curTab00 VALUES ('107023715722')
INSERT INTO #curTab00 VALUES ('107026169470')
INSERT INTO #curTab00 VALUES ('107018712598')
INSERT INTO #curTab00 VALUES ('107010321324')
INSERT INTO #curTab00 VALUES ('107011716531')
INSERT INTO #curTab00 VALUES ('107027314895')
INSERT INTO #curTab00 VALUES ('107023413930')
INSERT INTO #curTab00 VALUES ('107025670708')
INSERT INTO #curTab00 VALUES ('107027153175')
INSERT INTO #curTab00 VALUES ('107020326156')
INSERT INTO #curTab00 VALUES ('107022002023')
INSERT INTO #curTab00 VALUES ('107025567572')
INSERT INTO #curTab00 VALUES ('107027652973')
INSERT INTO #curTab00 VALUES ('107012606419')
INSERT INTO #curTab00 VALUES ('107021101996')
INSERT INTO #curTab00 VALUES ('107011896332')
INSERT INTO #curTab00 VALUES ('107010563933')
INSERT INTO #curTab00 VALUES ('107025285151')

--=================================================

-- SELECT DISTINCT cCodCli FROM #curTab00 WHERE cCodCli = '107018712598'

--==================================================

SET LANGUAGE spanish;
		
DECLARE @nTipCambio MONEY
SET @nTipCambio = (
SELECT nTipCamFij
FROM GENTTipCambio
WHERE LEFT(CAST(dFecTipCam AS DATE),10) ='2018-01-01')	

SELECT 
	CLI.cCodCliente, CLIM.cCodSbs, CRE.cCodCtaCre, 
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
	FechaDesembolso	=	LEFT(CAST(CRE.dFecDesCre AS DATE),10) , 
	TipoMoneda =
			CASE CRE.cCodTipMon
					WHEN '1' THEN 'SOLES'
					WHEN '2' THEN 'DOLARES'
			END ,		
	TipoCredito = STC.cDesTipCre, SubProductoCredito = STC.cDesSubCre ,
	EstadoCredito =
			 CASE CRE.cEstCreCon
				WHEN 'G' THEN 'CANCELADO' 
				ELSE D.cDesConCre
			 END ,
	TEM = CRE.nTasintCom, CuotasAprobadas	= CRE.nNumCuoApr, 
	DiasAtraso = CRE.nDiaAtrCre,	
	DestinoCredito = ISNULL(D2.cDescriDes,'NO REGISTRA') ,	
	CodigoAsesor = CRE.cCodUsuAna, NombreAsesor = SP.cNomPerson , 	
	CRE.cCodOficin,	Oficina = O.cDesOficin, Zona = ZON.cDesZona, 
	ZonaDesc = ZON.cAbrZona, CLI.cCodLinCre 

INTO #curTab01			-- DROP TABLE #curTab01

FROM KPYMCRECONVEN CRE
	INNER JOIN  [GENMCRECLI] CLI 
		ON CLI.cCodCtaCre = CRE.cCodCtaCre		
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
	INNER JOIN CMACHYOCLI.dbo.[CLIMCLIENTES] CLIM 
		ON CLIM.cCodCliente = CLI.cCodCliente
	--INNER JOIN #curTab00 C
		--ON C.cCodCli = CLI.cCodCliente

WHERE 
	CRE.cEstCreCon IN ('F','H') 	
	--CLI.cCodCliente = '107018712598'
ORDER BY CLI.cCodCliente

-- SELECT * FROM #curTab01
-- 53

CREATE NONCLUSTERED INDEX #curTab01_cCodCtaCre_IXN ON #curTab01 (cCodCtaCre)
CREATE NONCLUSTERED INDEX #curTab01_cCodCliente_IXN ON #curTab01 (cCodCliente)

-- SELECT * FROM #curTab01

--==============================================================================

SELECT * FROM KPYDPLANPAGCRE WHERE cCodCtaCre = '107064101001542702'

SELECT  
	A.cCodCtaCre, cNumCuoPla =  CAST(cNumCuoPla AS INT), 
	nDiaAtrCuo = 
				ISNULL(
				CASE WHEN C.cEstCreCon = 'F' THEN  B.nDiaAtrCuo   
					  ELSE D.nDiaAtrIni + D.nNumDiaAtr   
				END,0),  				
	DiasAtrasoPagos =	
	CASE WHEN C.cCodJudici = 'S' THEN 
			CASE WHEN B.cNumCuoPla = '001' THEN 
				ISNULL(D.nDiaAtrIni,0) + ISNULL(D.nNumDiaAtr,0)
			ELSE B.nDiaVenCuo 
			END 
		ELSE B.nDiaVenCuo  
	END 
	
-- INTO #curPlanPagos00			-- DROP TABLE #curPlanPagos00

FROM #curTab01 T
	INNER JOIN GENMCRECLI  A  
		ON T.cCodCtaCre = A.CCODCTACRE
	INNER JOIN KPYDPLANPAGCRE  B  
		ON A.CCODCTACRE = B.CCODCTACRE      
		AND A.CCODULTPLA = B.CCODPLAPAG   	
	INNER JOIN KPYMCRECONVEN C  
		ON A.CCODCTACRE = C.CCODCTACRE    	
	LEFT JOIN KJUMCREJUDICI D  
		ON C.CCODCTACRE = D.CCODCTACRE   		

WHERE 
	B.cCodEstPla <> 'X'
	AND B.cCodEstCuo = 'P'	
ORDER BY A.cCodCtaCre


SELECT
	*
FROM #curPlanPagos00
WHERE cCodCtaCre = '107002101011395492'


SELECT
	cCodCtaCre, CuoPaga = COUNT(cNumCuoPla), 
	ProDiaAtr =  ROUND(AVG(CAST(DiasAtrasoPagos AS DECIMAL(6,2))),0)
INTO #curPlanPagos01			-- DROP TABLE #curPlanPagos01
FROM #curPlanPagos00
--WHERE cCodCtaCre = '107002101011395492'
GROUP BY cCodCtaCre 

--============ AVAL ===============================================

SELECT * FROM #curTab01
SELECT * FROM KPYDGarLinCre
SELECT TOP 10 * FROM CMACHYOCLI..CLIMGARCLIENTE


SELECT 
	B.cCodLinCre, CodigoGarante = A.cCodCliente, A.cCodTipGar, X.cdestipgar  
INTO #curGarantias00			-- DROP TABLE #curGarantias00
FROM #curTab01 T
	INNER JOIN KPYDGarLinCre B
		ON T.cCodLinCre = B.cCodLinCre  
		--AND A.cCodCliente = B.cCodCliente
	INNER JOIN CMACHYOCLI..CLIMGARCLIENTE A			   
		ON A.CCODCLIENTE = B.CCODCLIENTE    
			AND A.CCODGARCLI = B.CCODGARCLI 
	LEFT JOIN GENDGarantia X
		ON X.ccodgarant = A.cCodTipGar 
			AND X.lconestado = '1'	
WHERE B.cCodEstGar = 'A'	
	--AND B.cCodLinCre = '0020129603'
ORDER BY T.cCodLinCre 

--===============================================

SELECT 	* FROM #curGarantias00
SELECT * FROM #curTab01

-- SELECT TOP 10 * FROM HYO00401.CRICMACHYO.dbo.urirccmae A 

SELECT   
	A.CCODSBS, A.CMESPRO, A.NCANENT, A.CCLAFIN 
INTO #curSBS00		-- DROP TABLE #curSBS00 
FROM #curTab01 B 
	INNER JOIN HYO00401.CRICMACHYO.dbo.urirccmae A 
		ON B.CCODSBS = A.CCODSBS
ORDER BY A.CCODSBS 

CREATE NONCLUSTERED INDEX #curSBS00_CCODSBS_IXN ON #curSBS00 (CCODSBS)

SELECT 
	DISTINCT  A.CCODSBS, A.CMESPRO, A.NCANENT, A.CCLAFIN
INTO #curSBS01		-- DROP TABLE #curSBS01
FROM #curSBS00 A

CREATE NONCLUSTERED INDEX #curSBS01_CCODSBS_IXN ON #curSBS01 (CCODSBS)

SELECT  
	A.CCODSBS, A.CMESPRO, NumEnt = A.NCANENT, A.CCLAFIN, 
	Calif = CASE A.CCLAFIN 
					WHEN 0 THEN 'NORMAL'					
					WHEN 1 THEN 'CPP'
					WHEN 2 THEN 'DEFICIENTE'
					WHEN 3 THEN 'DUDOSO'
					WHEN 4 THEN 'PERDIDA'
					WHEN 8 THEN 'NORMAL'
					ELSE 'NO REGISTRA' END											 		
INTO #curSBS02		-- DROP TABLE #curSBS04
FROM #curSBS01 A
ORDER BY A.CCODSBS

--========================================================================

SELECT * FROM #curTab01
SELECT * FROM #curPlanPagos01
SELECT * FROM #curGarantias00
SELECT * FROM #curSBS02


SELECT 
	A.*,
	CuotaPagadas = ISNULL(B.CuoPaga,0), PromedioAtraso = ISNULL(B.ProDiaAtr,0),
	C.CodigoGarante, C.cCodTipGar, C.cdestipgar,
	D.NumEnt, D.CCLAFIN, D.Calif
FROM #curTab01 A
	LEFT JOIN #curPlanPagos01 B
		ON A.cCodCtaCre = B.cCodCtaCre
	LEFT JOIN #curGarantias00 C
		ON C.cCodLinCre = A.cCodLinCre
	LEFT JOIN #curSBS02 D
		ON D.CCODSBS = A.cCodSbs
ORDER BY A.cCodCliente



DROP TABLE #curTab00
DROP TABLE #curTab01
DROP TABLE #curPlanPagos00
DROP TABLE #curPlanPagos01
DROP TABLE #curGarantias00
DROP TABLE #curSBS00
DROP TABLE #curSBS01
DROP TABLE #curSBS02


SET LANGUAGE spanish;
		
DECLARE @nTipCambio MONEY,	@dFecTipCam DATE					
SET @nTipCambio = (
SELECT nTipCamFij
FROM GENTTipCambio
WHERE LEFT(CAST(dFecTipCam AS DATE),10) ='2018-08-01')	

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
	MontoDesembSolesInteres = 
		CASE cre.cCodTipMon
			WHEN '1' THEN CRE.nMonCapDes + CRE.nMonIntPro
			WHEN '2' THEN @nTipCambio * CRE.nMonCapDes + CRE.nMonIntPro * @nTipCambio
		END ,							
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
	CRE.cCodTipCre, TipoCredito = STC.cDesTipCre, ProductoCredito = STC.cDesProCre, 
	SubProductoCredito = STC.cDesSubCre, TEM = CRE.nTasintCom, CuotasAprobadas	= CRE.nNumCuoApr, DiasAtraso = CRE.nDiaAtrCre,	
	CodigoAsesor = CRE.cCodUsuAna, NombreAsesor =	SP.cNomPerson , 	
	Oficina = O.cDesOficin, Zona = ZON.cDesZona, ZonaDet = ZON.cAbrZona	
INTO #curTab00							--  DROP TABLE #curTab00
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
WHERE
	CRE.cEstCreCon IN ('F','H')

SELECT * FROM #curTab00

SELECT 
	TipoCredito = ISNULL(TipoCredito,'TOTAL'),
	SubProductoCredito = ISNULL(SubProductoCredito,'TOTAL'),
	Clientes = COUNT(DISTINCT CodigoCliente), Cuentas = COUNT(DISTINCT CodigoCredito),
	SaldoCapital = SUM(SaldoCapital), CarteraAtrasada = SUM(SaldoVencido + SaldoJudicial)
FROM #curTab00
WHERE SaldoCapital > 0
	AND cCodTipCre IN ('02','13')
	AND SubProductoCredito = 'EMPRESARIAL'
GROUP BY GROUPING SETS((TipoCredito,SubProductoCredito),())	



SELECT 
	TipoCredito = ISNULL(TipoCredito,'TOTAL'),
	SubProductoCredito = ISNULL(SubProductoCredito,'TOTAL'),
	--MontoDesembolsoSoles,
	Clientes = COUNT(DISTINCT CodigoCliente), Cuentas = COUNT(DISTINCT CodigoCredito),
	SaldoCapital = SUM(SaldoCapital), CarteraAtrasada = SUM(SaldoVencido + SaldoJudicial)
FROM #curTab00
WHERE SaldoCapital > 0
	AND cCodTipCre IN ('02','13')
	AND SubProductoCredito = 'EMPRESARIAL'
	AND MontoDesembolsoSoles BETWEEN 200 AND 5000 
GROUP BY GROUPING SETS((TipoCredito,SubProductoCredito),())	
ORDER BY TipoCredito ASC




SELECT * 
FROM [GENTOficinas] O 
	INNER JOIN [Gentofizonas] GOZ
		ON GOZ.cCodOficin = O.cCodOficin 
		AND GOZ.lEstZonOfi = '1'
	INNER JOIN [GentZonas] ZON
		ON ZON.nCodZona = GOZ.nCodZona	
WHERE O.lConEstado = '1'			


----- SOLO CONSUMO ==============

SELECT * FROM #curTab00
WHERE cCodTipCre = '03'
	AND DiasAtraso BETWEEN 60 AND 90
-



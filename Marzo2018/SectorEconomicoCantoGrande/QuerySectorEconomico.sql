

SET LANGUAGE spanish;
		
DECLARE @nTipCambio MONEY,	@dFecTipCam DATE					
SET @nTipCambio = (
SELECT nTipCamFij
FROM GENTTipCambio
WHERE LEFT(CAST(dFecTipCam AS DATE),10) ='2018-02-01')	

SELECT 
	NroDocumento =  ISNULL(CLIM.cNroDocIde,CLIM.cNroDocTri), CodigoCliente = CLI.cCodCliente, 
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
	TipoCredito = STC.cDesTipCre, ProductoCredito = STC.cDesProCre, 
	SubProductoCredito = STC.cDesSubCre ,
	DestinoCredito = ISNULL(D2.cDescriDes,'NO REGISTRA') ,	
	TEM = CRE.nTasintCom, CuotasAprobadas	= CRE.nNumCuoApr ,	
	cCodSecEco = ISNULL(CLIM.cCodSecEco,'X'), 
	SectorEconomico = ISNULL(SE.cDesSecEco, 'NO REGISTRA'),	
	CodigoAsesor = CRE.cCodUsuAna, NombreAsesor =	SP.cNomPerson , 	
	Oficina = O.cDesOficin, Zona = ZON.cDesZona, ZonaDetalle = ZON.cAbrZona 	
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
	INNER JOIN CMACHYOCLI.dbo.CLIMPERNAT PN
		ON PN.cCodCliente = CLIM.cCodCliente
	LEFT JOIN gentsececon SE
		ON SE.cCodSecEco = CLIM.cCodSecEco		
WHERE	
	CRE.cEstCreCon IN ('F','H','G')	
	AND CRE.cCodOficin = '034'
	AND SE.cCodSecEco = 'I'
	--AND CRE.cCodTipCre = '03'
	--AND CRE.dFecDesCre >= '20170101'	
	--AND CRE.cCodUsuAna = 'LOCHOA'
	--AND CLIM.cNomCliente LIKE '%NATHKAR%'
	--AND PN.cCodPaiNac != 'PER'


/*
	SELECT *
	FROM gentsececon
*/
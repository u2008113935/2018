

/*
	
	Solicito que me remitas la data de clientes de la agencia con la siguiente información
	zona , distrito , provincia , departamento , de su fuente de ingreso y de su dirección , tipo de producto , 
	subproducto, con la finalidad de poder identificar los clientes que se afectaron , 
	sobre todo considerar su actividad económica y sector , 

*/

/*

SELECT TOP 5 * FROM CMACHYOCLI.dbo.[CLIMCLIENTES]  
WHERE cCodCliente = '107012504683'

SELECT * FROM [GENTOficinas] WHERE cDesOficin LIKE '%REAL%HUANUCO%'

*/

SET LANGUAGE spanish;
		
DECLARE @nTipCambio MONEY,	@dFecTipCam DATE					
SET @nTipCambio = (
SELECT nTipCamFij
FROM GENTTipCambio
WHERE LEFT(CAST(dFecTipCam AS DATE),10) ='2018-01-01')	

SELECT 
	NroDocumento =  ISNULL(CLIM.cNroDocIde,CLIM.cNroDocTri), 
	CodigoCliente = CLI.cCodCliente, 
	NombreCliente = CLIM.cNomCliente, 	
	PN.cCodPaiNac, CLIM.cDirCliente,	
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
	TipoCredito = STC.cDesTipCre, ProductoCredito = STC.cDesProCre, 
	SubProductoCredito = STC.cDesSubCre ,
	DestinoCredito = ISNULL(D2.cDescriDes,'NO REGISTRA') ,	
	TEM = CRE.nTasintCom, CuotasAprobadas	= CRE.nNumCuoApr ,	
	CodigoAsesor = CRE.cCodUsuAna, NombreAsesor =	SP.cNomPerson , 	
	Oficina = O.cDesOficin	,Zona = ZON.cDesZona	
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
WHERE
	--CRE.cCodCtaCre = '107014101004547210'	
	CRE.cEstCreCon IN ('F','H')	
	--AND CRE.cCodTipCre = '03'
	--AND CRE.dFecDesCre >= '20170101'
	--CRE.cCodOficin = '135'
	--AND CRE.cCodUsuAna = 'LOCHOA'
	--AND CLIM.cNomCliente LIKE '%NATHKAR%'
	AND PN.cCodPaiNac != 'PER'

/*
SELECT TOP 10 * FROM CMACHYOCLI.dbo.CLIMPERNAT 
WHERE cCodPaiNac != 'PER'

SELECT TOP 10 * FROM CMACHYOCLI.dbo.[CLIMCLIENTES] CLIM 

*/


-- select *  from gentzonas

/*
	--CRE.cCodCtaCre = '107034101002885124'	
	CRE.cCodOficin = '078'
	AND CRE.cEstCreCon IN ('F','H')
	
SELECT  -- *,
		cCODCUENTA , cCodTipOpe, cHorKardex , dFecHorSis
FROM GENMKardex
WHERE cCODCUENTA = '107034101002885124'
	AND cCodTipOpe = '1001'


SELECT * 
FROM GENTTipOperac
WHERE lConEstado = 1 AND cCodTipKar = 'KPY'
*/

/*
select o.*, zon.*
from  [GENTOficinas] O 
		
	INNER JOIN [Gentofizonas] GOZ
		ON GOZ.cCodOficin = O.cCodOficin and GOZ.lEstZonOfi = '1'
	INNER JOIN [GentZonas] ZON
		ON ZON.nCodZona = GOZ.nCodZona	
where O.cCodOficin = '135'
*/
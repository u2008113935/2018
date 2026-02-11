
/*
SELECT * 
FROM KPYDSalOpeCre
WHERE dFecRegOpe >= '2017-01-01'
ORDER BY dFecRegOpe
*/

--=========================================

SET LANGUAGE spanish;
		
DECLARE @nTipCambio MONEY
SET @nTipCambio = (
SELECT nTipCamFij
FROM GENTTipCambio
WHERE LEFT(CAST(dFecTipCam AS DATE),10) ='2018-02-01')	

SELECT 	
	A.cCodCtaCre, A.cCodMotSalOpe, B.cDesMotSalOpe, A.dFecRegOpe,
	TipoCredito = STC.cDesTipCre, ProductoCredito = STC.cDesProCre, 
	SubProductoCredito = STC.cDesSubCre,
	NroDocumento =  ISNULL(CLIM.cNroDocIde,CLIM.cNroDocTri), 
	CodigoCliente = CLI.cCodCliente, 
	NombreCliente = CLIM.cNomCliente, TipoPersona = TP.cDesClaPer,		
	CodigoCredito = CRE.cCodCtaCre, MontoDesembolso = CRE.nMonCapDes ,
	Moneda = CASE cre.cCodTipMon
					WHEN '1' THEN 'SOLES'
					WHEN '2' THEN 'DOLARES'
					END ,
	TipoCambio = @nTipCambio,
	MontoDesembolsoSoles =	CASE cre.cCodTipMon
									WHEN '1' THEN CRE.nMonCapDes
									WHEN '2' THEN @nTipCambio * CRE.nMonCapDes
							END,
	CuotasAprobadas	= CRE.nNumCuoApr ,		
	Oficina = O.cDesOficin, Zona = ZON.cDesZona, ZonaNombre = ZON.cAbrZona 						 
FROM KPYDSalOpeCre A
	INNER JOIN KPYTMotSalOpe B
		ON B.cCodMotSalOpe = A.cCodMotSalOpe
		AND B.lEstMotSalOpe = '1'
	INNER JOIN KPYMCRECONVEN CRE
		ON CRE.cCodCtaCre = A.cCodCtaCre
	INNER JOIN [KPYTSUBTIPCRE] STC
		ON CRE.cCodTipCre = STC.cCodTipCre 
		AND CRE.cCodProduc = STC.cCodProduc 
		AND CRE.cCodSubPro = STC.cCodSubPro 
		AND STC.lEstado = '1'
	INNER JOIN [GENMCRECLI] CLI 
		ON CLI.cCodCtaCre = CRE.cCodCtaCre
	INNER JOIN CMACHYOCLI_MANIANA.dbo.[CLIMCLIENTES] CLIM 
		ON CLIM.cCodCliente = CLI.cCodCliente
	INNER JOIN [GENTOficinas] O 
		ON O.cCodOficin = CRE.cCodOficin 
		AND O.lConEstado = '1'			
	INNER JOIN [Gentofizonas] GOZ
		ON GOZ.cCodOficin = O.cCodOficin 
		AND GOZ.lEstZonOfi = '1'
	INNER JOIN [GentZonas] ZON
		ON ZON.nCodZona = GOZ.nCodZona	
	INNER JOIN GENTClaPersona TP
		ON TP.cCodClaPer = CLIM.cCodClaPer
WHERE A.dFecRegOpe >= '2017-01-01'
	AND A.cCodTipKar = 'KPY'
	AND CRE.cCodTipCre IN ('05','06','07','08','09','10','11','12')
ORDER BY A.dFecRegOpe


/*

SELECT 
	TOP 10 *
FROM CMACHYOCLI_MANIANA.dbo.[CLIMCLIENTES] CLIM 

*/
-- cCodClaPer 1

-- SELECT * FROM GENTClaPersona

/*

SELECT 
	DISTINCT cCodTipCre, cDesTipCre
FROM [KPYTSUBTIPCRE]
WHERE lEstado = '1'
ORDER BY cCodTipCre

*/

--============================

/*

SELECT * FROM KPYTMotSalOpe
WHERE lEstMotSalOpe = '1'

*/

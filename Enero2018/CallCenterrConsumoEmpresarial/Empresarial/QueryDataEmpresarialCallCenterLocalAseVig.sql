


SELECT 	
	A.cCodCliente, A.cCodSbs, A.cNroDocIde, A.cNomCliente, 
	A.ApellidoPaterno, A.ApellidoMaterno, A.Nombres, 
	NombreCliente = A.cNomCliente1, 
	CorreoCliente = ISNULL(A.cCorEleCli,''),
	Telefono = A.cNroTelPer, DireccionCliente = A.cDirCliente,
	Distrito = A.cNomDistri, Provincia = A.cNomProvin, Departamento = A.cNomDepart,
	Conyugue = A.cCodConyug, CodigoCredito = A.ccodctacre, 
	CodigoSolicitud = A.cCodSolCre,
	A.cCodProduc, A.cCodSubPro, 
	TipoCredito = STC.cDesTipCre, SubProductoCredito = STC.cDesSubCre,
	TipoMoneda =
		CASE CRE.cCodTipMon
				WHEN '1' THEN 'SOLES'
				WHEN '2' THEN 'DOLARES'
		END ,
	MontoDesembolsado = A.nMonCapDes, CapitalPagado = A.nMonCapPag, --A.nNumCuoApr,  
	FechaDesembolso = LEFT(CAST(A.dFecDesCre AS DATE),10), 
	TEM = A.nTasIntCom, 
	A.cCodConven, Campania = ISNULL(CN.cDesConven,'NO REGISTRA'),	
	A.CuotasAprobadas, A.CuotasPagadas, A.PorcPago,
	MaxAtraso = A.nDiaAtrCuoMax, A.nDiaVenCuoMax,
	A.JulCalSBS, A.JulEntSBS, A.AgoCalSBS, A.AgoEntSBS, A.SepCalSBS, A.SepEntSBS, 
	A.OctCalSBS, A.OctEntSBS, A.NovCalSBS, A.NovEntSBS, A.DicCalSBS, A.DicEntSBS,
	CodAsesor = A.cCodUsuAna, NombreAsesor = P.cNomPerson, 
	Email = CO.cCorreoEle, 
	--T.cCodTipTel, 
	CelularCMAC =  ISNULL(T.cNumTelPer,''),
	CodOficina = A.cCodOficin,
	Oficina = O.cDesOficin, Zona = ZON.cDesZona, ZonaDet = ZON.cAbrZona 		
FROM EmpresarialV01 A
	INNER JOIN HYO00434.SOFCMACHYO_DIARIO_MANIANA.dbo.[sipmpersonal] P
		ON P.cCodPerson COLLATE SQL_Latin1_General_CP1_CI_AS = A.cCodUsuAna
	INNER JOIN HYO00434.SOFCMACHYO_DIARIO_MANIANA.dbo.GENTCorreoUsu CO
		ON CO.cCodUsuari = P.cCodPerson	
	LEFT JOIN HYO00434.SOFCMACHYO_DIARIO_MANIANA.dbo.SIPDTelefonoPer T
		ON T.cCodPerson = P.cCodPerson
		AND T.cCodTipTel = 'CEI'
	INNER JOIN HYO00434.SOFCMACHYO_DIARIO_MANIANA.dbo.[GENTOficinas] O 
		ON O.cCodOficin COLLATE SQL_Latin1_General_CP1_CI_AS = A.cCodOficin 
		AND O.lConEstado = '1'			
	INNER JOIN HYO00434.SOFCMACHYO_DIARIO_MANIANA.dbo.[Gentofizonas] GOZ
		ON GOZ.cCodOficin = O.cCodOficin 
		AND GOZ.lEstZonOfi = '1'
	INNER JOIN HYO00434.SOFCMACHYO_DIARIO_MANIANA.dbo.[GentZonas] ZON
		ON ZON.nCodZona = GOZ.nCodZona	
	LEFT JOIN HYO00434.SOFCMACHYO_DIARIO_MANIANA.dbo.[KPYMConvenios] CN
        ON CN.cCodConven COLLATE SQL_Latin1_General_CP1_CI_AS = A.cCodConven 
		--AND CN.cCodEstCon = 'A'
	INNER JOIN HYO00434.SOFCMACHYO_DIARIO_MANIANA.dbo.KPYMCRECONVEN CRE
		ON CRE.cCodCtaCre COLLATE SQL_Latin1_General_CP1_CI_AS = A.ccodctacre
	INNER JOIN HYO00434.SOFCMACHYO_DIARIO_MANIANA.dbo.[KPYTSUBTIPCRE] STC
		ON CRE.cCodTipCre = STC.cCodTipCre 
		AND CRE.cCodProduc = STC.cCodProduc 
		AND CRE.cCodSubPro = STC.cCodSubPro 
		AND STC.lEstado = '1'

-- 8,194
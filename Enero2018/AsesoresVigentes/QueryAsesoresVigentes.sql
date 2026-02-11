
SELECT  Zona = ZON.cAbrZona, -- P.cCodOficin, 
		Oficina = O.cDesOficin, P.cCodPerson, P.cNomPerson, NroDocumento = P.cNumDocIde,
		-- P.cCodAreaCmac, 
		Email = CO.cCorreoEle, 
		cCodTipTel = ISNULL(T.cCodTipTel,''), 
		cNumTelPer = ISNULL(T.cNumTelPer,''),
		R.cDesAreaCmac,  --P.cCodGruPer,
		-- B.cCodGruPer, 
		UltimoCargo		= B.cDesCarPer , Nivel = ISNULL(D.cDesClaSub,'NO INDICA'),
		FecIng	= LEFT(CAST(P.dFecIngIns AS DATE),10), 		
		AniosLaborados  = DATEDIFF(YEAR,P.dFecIngIns,GETDATE()),
		MesesLaborados  = DATEDIFF(MONTH,P.dFecIngIns,GETDATE())
		--FecCes			= ISNULL(LEFT(CAST(P.dFecCesIns AS DATE),10),''),		
		--EstadoLaboral	= CASE P.cCodEstPer
		--					WHEN 'C' THEN 'CESADO'
		--					WHEN 'A' THEN 'VIGENTE'
		--					ELSE 'NO INDICA'
		--				  END		
		,R.cCodAreaCmac, B.cCodGruPer		
FROM [sipmpersonal] P			
	INNER JOIN SIPTAreaCmac R
		ON R.cCodAreaCmac = P.cCodAreaCmac 
		AND R.lConEstado = '1'
	INNER JOIN SIPTCARGOPER B
		ON B.cCodGruPer = P.cCodGruPer 																	
	LEFT JOIN [SIPDIncAsiPon] C 																											
		ON C.cCodPerson = P.cCodPerson	
		AND C.cCodPeriodo = '2017/12'
		AND C.cCodSituac = 'A'										
	LEFT JOIN [SIPTClaSubNiv] D 							
		ON	D.cCodNivel = C.cCodNivel 
		AND D.cCodSubNiv = C.cCodSubNiv 
		AND D.cCodClaSub = C.cCodClaSub 
		AND D.lConEstado = '1' 
		AND D.nCodPAPApr =	'8'
	INNER JOIN [GENTOficinas] O 
		ON O.cCodOficin = P.cCodOficin 
		AND O.lConEstado = '1'			
	INNER JOIN [Gentofizonas] GOZ
		ON GOZ.cCodOficin = O.cCodOficin 
		AND GOZ.lEstZonOfi = '1'
	INNER JOIN [GentZonas] ZON
		ON ZON.nCodZona = GOZ.nCodZona	
	INNER JOIN SOFCMACHYO_DIARIO_MANIANA.DBO.GENTCorreoUsu CO
		ON CO.cCodUsuari = P.cCodPerson	
	LEFT JOIN SIPDTelefonoPer T
		ON T.cCodPerson = P.cCodPerson
		AND T.cCodTipTel = 'CEI'

WHERE P.dFecCesIns IS NULL	
		--AND R.cCodAreaCmac IN ('ACR') --, 'DCN', 'DCE','DCM','DCH','ACR','ADM')
		--AND B.cCodGruPer IN ('013','057')		
		--AND B.cCodGruPer IN ('026','042','115','117','118','119','120','ACM','AHD','AIC','ALE','JCH','JDC','JME',
		--'TAS','ADM','057','013')
		AND P.cNomPerson LIKE '%Macha%Lopez%Albert%'
		--AND B.cDesCarPer LIKE '%%'		
		--AND P.dFecCesIns >= '20170101'
		--AND O.cCodOficin != '001' 
ORDER BY  ZON.cDesZona, P.cCodOficin   --, R.cCodAreaCmac

-- (1,494 row(s) affected)



/*

SELECT 
	*
FROM [sipmpersonal]
WHERE cCodPerson = 'LARAND'

SELECT TOP 10 * FROM SIPDEvaPersonal

SELECT TOP 10 * FROM SIPDTelefonoPer WHERE cCodPerson = 'LARAND'

*/


/*
	SELECT * 
	FROM SIPTAreaCmac
	WHERE lConEstado = 1
		AND cCodAreaCmac IN ('ACR','ADM','DNN','SGN')


	SELECT cCodAreaCmac, cDesAreaCmac
	FROM SIPTAreaCmac
	WHERE lConEstado = 1
	GROUP BY cCodAreaCmac, cDesAreaCmac
	ORDER BY cDesAreaCmac


	SELECT * FROM [HYO00402].SOFCMACHYO_DIARIO_MANIANA.DBO.SIPTCARGOPER B
	WHERE B.cCodGruPer NOT IN ('PRA','OOO','034','032','028')
	

	SELECT 
	FROM [HYO00402].SOFCMACHYO_DIARIO_MANIANA.DBO.[sipmpersonal] P
	WHERE 

	SELECT TOP 1 * FROM SIPMPersonal
	SELECT * FROM SIPTAreaCmac WHERE lConEstado = 1
	SELECT * FROM SIPTCapCarOrg
	SELECT * FROM SOFCMACHYO_DIARIO_NOCHE.DBO.GENTCorreoUsu 								

*/
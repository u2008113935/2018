

-- SELECT * FROM [GentZonas]

SELECT  
	ZON.nCodZona, ZON.cDesZona,
	Zona = ZON.cAbrZona, P.cCodOficin, 
	Oficina = O.cDesOficin, P.cCodPerson, P.cNomPerson, NroDocumento = P.cNumDocIde,
	-- P.cCodAreaCmac, 
	Email = CO.cCorreoEle, 
	T.cCodTipTel, T.cNumTelPer,
	R.cDesAreaCmac,  --P.cCodGruPer,
	-- B.cCodGruPer, 
	UltimoCargo		= B.cDesCarPer , --Nivel = ISNULL(D.cDesClaSub,'NO INDICA'),
	--FecIng	= LEFT(CAST(P.dFecIngIns AS DATE),10), 
	FecCes			= ISNULL(LEFT(CAST(P.dFecCesIns AS DATE),10),''),		
	EstadoLaboral	= CASE P.cCodEstPer
						WHEN 'C' THEN 'CESADO'
						WHEN 'A' THEN 'VIGENTE'
						ELSE 'NO INDICA'
					  END		
	,R.cCodAreaCmac, B.cCodGruPer
	--MesesLaborados  = DATEDIFF(MONTH,P.dFecIngIns,GETDATE())
-- INTO #curTab00					-- DROP TABLE #curTab00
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
	INNER JOIN GENTCorreoUsu CO
		ON CO.cCodUsuari = P.cCodPerson	
	LEFT JOIN SIPDTelefonoPer T
		ON T.cCodPerson = P.cCodPerson
		AND T.cCodTipTel = 'CEI'
WHERE P.dFecCesIns IS NOT NULL	
	--AND R.cCodAreaCmac IN ('DNN') --('SGN','DCN','DCM','DCE','DCH') -- ('ADM') --('ACR') 
	--AND B.cCodGruPer IN ('JNR') --('SDN') -- ('ADM') --('013','057')				
	--AND P.cNomPerson LIKE '%cruz%vilca%'
	--AND B.cDesCarPer LIKE '%%'		
	AND P.dFecCesIns >= '20150101'
ORDER BY  ZON.cDesZona, P.cCodOficin   --, R.cCodAreaCmac

-- (1,494 row(s) affected)

-- SELECT * FROM #curTab00


SELECT * FROM #curTab00
WHERE nCodZona = '2'
	AND Oficina != 'OF. PRINCIPAL'

	
SELECT 
	cDesZona, Zona, Oficina, 
	Cantidad = COUNT(DISTINCT cCodPerson)
FROM #curTab00
WHERE nCodZona = '2'
	AND Oficina != 'OF. PRINCIPAL'
GROUP BY cDesZona, Zona, Oficina 
ORDER BY COUNT(DISTINCT cCodPerson) DESC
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
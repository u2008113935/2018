

SELECT 
	--TOP 10 
	Edad = DATEDIFF(YEAR,dFecNacPer,GETDATE()) 
FROM [sipmpersonal]
WHERE cNumDocIde = '43111949'       

-- SELECT * FROM [GentZonas]

DECLARE @cCodPeriodo CHAR(7), @nCodPAPApr INT
SET @cCodPeriodo = (SELECT MAX(cCodPeriodo) FROM [SIPDIncAsiPon])
SET @nCodPAPApr = (SELECT MAX(nCodPAPApr) FROM [SIPTClaSubNiv])

SELECT  
	--ZON.nCodZona, ZON.cDesZona,
	--Zona = ZON.cAbrZona, 
	P.cCodOficin, 
	Oficina = O.cDesOficin, 
	P.cCodPerson, P.cNomPerson, 
	NroDocumento = P.cNumDocIde,
	-- P.cCodAreaCmac, 
	Edad = DATEDIFF(YEAR,dFecNacPer,GETDATE()), 
	Email = CO.cCorreoEle, 
	--T.cCodTipTel, T.cNumTelPer,
	R.cDesAreaCmac,  --P.cCodGruPer,
	-- B.cCodGruPer, 
	Cargo = B.cDesCarPer , Nivel = ISNULL(D.cDesClaSub,'NO INDICA')
	,B.cCodGruPer,R.cCodAreaCmac
	--FecIng	= LEFT(CAST(P.dFecIngIns AS DATE),10), 
	--FecCes			= ISNULL(LEFT(CAST(P.dFecCesIns AS DATE),10),''),		
	/*
	EstadoLaboral	= CASE P.cCodEstPer
						WHEN 'C' THEN 'CESADO'
						WHEN 'A' THEN 'VIGENTE'
						ELSE 'NO INDICA'
					  END	
	*/	
	--,R.cCodAreaCmac, B.cCodGruPer
	--MesesLaborados  = DATEDIFF(MONTH,P.dFecIngIns,GETDATE())
INTO #curTab00					-- DROP TABLE #curTab00
FROM [sipmpersonal] P			
	LEFT JOIN SIPTAreaCmac R
		ON R.cCodAreaCmac = P.cCodAreaCmac 
		AND R.lConEstado = '1'
	LEFT JOIN SIPTCARGOPER B
		ON B.cCodGruPer = P.cCodGruPer 																	
	LEFT JOIN [SIPDIncAsiPon] C 																											
		ON C.cCodPerson = P.cCodPerson	
		AND C.cCodPeriodo = @cCodPeriodo
		AND C.cCodSituac = 'A'										
	LEFT JOIN [SIPTClaSubNiv] D 							
		ON	D.cCodNivel = C.cCodNivel 
		AND D.cCodSubNiv = C.cCodSubNiv 
		AND D.cCodClaSub = C.cCodClaSub 
		AND D.lConEstado = '1' 
		AND D.nCodPAPApr =	@nCodPAPApr
	LEFT JOIN [GENTOficinas] O 
		ON O.cCodOficin = P.cCodOficin 
		AND O.lConEstado = '1'			
	LEFT JOIN [Gentofizonas] GOZ
		ON GOZ.cCodOficin = O.cCodOficin 
		AND GOZ.lEstZonOfi = '1'
	LEFT JOIN [GentZonas] ZON
		ON ZON.nCodZona = GOZ.nCodZona	
	LEFT JOIN GENTCorreoUsu CO
		ON CO.cCodUsuari = P.cCodPerson	
	--LEFT JOIN SIPDTelefonoPer T
		--ON T.cCodPerson = P.cCodPerson
		--AND T.cCodTipTel = 'CEI'
WHERE P.dFecCesIns IS NULL	
	--AND R.cCodAreaCmac IN ('DNN') --('SGN','DCN','DCM','DCE','DCH') -- ('ADM') --('ACR') 
	AND B.cCodGruPer IN ('ADM','013','057','JNR')				
	--AND P.cNomPerson LIKE '%Rojas%Alfonso%'
	--AND B.cDesCarPer LIKE '%%'		
	--AND P.dFecCesIns >= '20170101'
	--AND O.cDesOficin LIKE '%huayu%'
	--AND P.cNumDocIde = '40888562'
	--AND P.cCodOficin IN ('002') 
ORDER BY  ZON.cDesZona, P.cCodOficin   --, R.cCodAreaCmac

-- (1,494 row(s) affected)

SELECT * FROM #curTab00
-- 1977

SELECT 
	cCodOficin, Oficina, 
	Cantidad = COUNT(DISTINCT NroDocumento)
INTO #curTotal00								-- DROP TABLE #curTotal00
FROM #curTab00
WHERE cCodGruPer IN ('013','057')				
	AND cCodOficin != '001'
GROUP BY cCodOficin, Oficina
ORDER BY cCodOficin, Oficina


SELECT 
	cCodOficin, Oficina, Cargo, Edad,
	Cantidad = COUNT(DISTINCT NroDocumento)
INTO #curTab01								-- DROP TABLE #curTab01
FROM #curTab00
WHERE cCodGruPer IN ('013','057')				
GROUP BY cCodOficin, Oficina, Cargo, Edad
ORDER BY cCodOficin, Oficina, Cargo, Edad

SELECT * FROM #curTab01

SELECT 
	cCodOficin, Oficina,
	Edad_14_25 = CASE WHEN Edad BETWEEN 14 AND 25 THEN SUM(Cantidad) END, 	
	Edad_26_41 = CASE WHEN Edad BETWEEN 26 AND 41 THEN SUM(Cantidad) END, 	
	Edad_42_60 = CASE WHEN Edad BETWEEN 42 AND 60 THEN SUM(Cantidad) END, 	
	Edad_61_aMas = CASE WHEN Edad BETWEEN 61 AND 500 THEN SUM(Cantidad) END	
INTO #curTab02					-- DROP TABLE #curTab02
FROM #curTab01
WHERE cCodOficin != '001'
GROUP BY cCodOficin, Oficina, Edad
ORDER BY cCodOficin, Oficina

SELECT * FROM #curTab02

SELECT 
	cCodOficin, Oficina,
	Edad_14_25 = SUM(ISNULL(Edad_14_25,0)),
	Edad_26_41 = SUM(ISNULL(Edad_26_41,0)),
	Edad_42_60 = SUM(ISNULL(Edad_42_60,0)),
	Edad_61_aMas = SUM(ISNULL(Edad_61_aMas,0))	
INTO #curTab03			-- DROP TABLE #curTab03
FROM #curTab02
GROUP BY cCodOficin, Oficina
ORDER BY cCodOficin, Oficina

SELECT 
	cCodOficin, Oficina, Edad_14_25, Edad_26_41, Edad_42_60, Edad_61_aMas,
	Total = (Edad_14_25 + Edad_26_41 + Edad_42_60 + Edad_61_aMas)
INTO #curTab04				-- DROP TABLE #curTab04
FROM #curTab03
ORDER BY cCodOficin, Oficina

SELECT * FROM #curTab04
SELECT * FROM #curTotal00

SELECT * FROM GENTOficinas
SELECT * FROM GENTTipOficin

SELECT 	
	NroPersonal = COUNT(DISTINCT NroDocumento)
FROM #curTab00
-- 1965

SELECT 	
	UltimoCargo,
	NroPersonal = COUNT(DISTINCT NroDocumento)
FROM #curTab00
GROUP BY UltimoCargo
ORDER BY UltimoCargo
-- 1965

SELECT 
	cCodOficin, Oficina, --UltimoCargo,
	NroPersonal = COUNT(DISTINCT NroDocumento)
FROM #curTab00
GROUP BY cCodOficin, Oficina--, UltimoCargo
ORDER BY cCodOficin, Oficina--, UltimoCargo



--SELECT * FROM #curTab00
--WHERE nCodZona = '2'
--	AND Oficina != 'OF. PRINCIPAL'

	
--SELECT 
--	cDesZona, Zona, Oficina, 
--	Cantidad = COUNT(DISTINCT cCodPerson)
--FROM #curTab00
--WHERE nCodZona = '2'
--	AND Oficina != 'OF. PRINCIPAL'
--GROUP BY cDesZona, Zona, Oficina 
--ORDER BY COUNT(DISTINCT cCodPerson) DESC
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
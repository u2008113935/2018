

/*
SELECT 
	cCodTipCre, cDesTipCre
FROM KPYTSubTipCre 
WHERE lEstado = '1'
GROUP BY cCodTipCre, cDesTipCre
*/

/*

SELECT 
	cCodTipCre, cDesTipCre
FROM [KPYTSUBTIPCRE] STC
WHERE STC.lEstado = '1'
GROUP BY cCodTipCre, cDesTipCre
ORDER BY cCodTipCre
		
*/

SELECT	B.cCodCliente,
		A.ccodctacre,	A.cCodSolCre,	A.cCodOficin, 
		A.cCodProduc,	A.cCodSubPro,	A.nMonCapDes, 
		A.nMonCapPag,	A.nNumCuoApr,	A.dFecDesCre,
		A.nTasIntCom,	A.cCodUsuAna,	B.cCodUltPla,
		C.cNomCliente,	C.cNroDocIde,   nNroMesRojo = 0,
		nMaxDiaAtr = 0, nNroCuoPag = 0,	nNroIfis = 0,
		cCodSbs = CAST('' AS CHAR(10)),	B.cCodLinCre,
		nNumEvaMes = 0, NPRODIAATR = 0, A.cCodConven,
		C.cCorEleCli,	C.cNroTelPer
INTO #TMPCREDITOS				-- DROP TABLE #TMPCREDITOS
FROM KPYMCRECONVEN A				--166449	166681
	INNER JOIN GENMCreCli B
		ON A.cCodCtaCre = B.cCodCtaCre	
	INNER JOIN CMACHYOCLI_TARDE..climclientes C
		ON B.ccodcliente = C.ccodcliente
	INNER JOIN CMACHYOCLI_TARDE..climpernat D
		ON C.ccodcliente = D.ccodcliente
WHERE A.cEstCreCon = 'F'
	AND A.cCodTipMon = '1'
	AND A.cCodTipCre IN ('02','13')
	AND A.dFecDesCre >= '20160101'

-- SELECT * FROM #TMPCREDITOS
	
CREATE CLUSTERED INDEX #TMPCREDITOS_ccodctacre ON #TMPCREDITOS(ccodctacre)
CREATE NONCLUSTERED INDEX #TMPCREDITOS_cCodSolCre ON #TMPCREDITOS(cCodSolCre)
CREATE NONCLUSTERED INDEX #TMPCREDITOS_cNroDocIde ON #TMPCREDITOS(cNroDocIde)
CREATE NONCLUSTERED INDEX #TMPCREDITOS_cCodCliente ON #TMPCREDITOS(cCodCliente)

--LISTADO DE CLIENTES EN TOTAL

SELECT DISTINCT cCodCliente
INTO #TMPCLIENTES		-- DROP TABLE #TMPCLIENTES
FROM #TMPCREDITOS


--LLENAR CÓDIGO SBS
	UPDATE A							--27986
	SET A.cCodSbs = B.cCodSbs
	FROM #TMPCREDITOS A
		INNER JOIN CRICMACHYO_DIARIO..URIRCCMAE B
			ON A.cNroDocIde = B.cnudoci
	WHERE B.CTIDOCI ='1'
		AND B.ctipper = '1'

--=======================================================
--CALIFICACIÓN EN LOS ÚLTIMOS 9 MESES
--=======================================================
	--MARCAR CLIENTES SIN CALIFICACIÓN 100% NORMAL MES 1
	UPDATE A							--27986
	SET nNroMesRojo = nNroMesRojo + 1
	FROM #TMPCREDITOS A
		INNER JOIN CRICMACHYO_DIARIO..URIRCCMAE B
			ON A.cNroDocIde = B.cnudoci
	WHERE B.CTIDOCI = '1'
		AND B.ctipper = '1'
		--AND (B.NPORCAL0 = 100.00 OR CCLAFIN = 0)
		AND (B.NPORCAL0 != 100.00 OR CCLAFIN != 0)

	-- MES 2
	UPDATE A							--27986
	SET nNroMesRojo = nNroMesRojo + 1
	FROM #TMPCREDITOS A
		INNER JOIN CRICMACHYO_DIARIO..urirccmae_1 B
			ON A.cNroDocIde = B.cnudoci
	WHERE B.CTIDOCI ='1'
		AND B.ctipper = '1'
		AND (B.NPORCAL0 != 100.00 OR CCLAFIN != 0)

	-- MES 3
	UPDATE A							--27986
	SET nNroMesRojo = nNroMesRojo + 1
	FROM #TMPCREDITOS A
		INNER JOIN CRICMACHYO_DIARIO..URIRCCMAE_2 B
			ON A.cNroDocIde = B.cnudoci
	WHERE B.CTIDOCI ='1'
		AND B.ctipper = '1'
		AND (B.NPORCAL0 != 100.00 OR CCLAFIN != 0)

	-- MES 4
	UPDATE A							--27986
	SET nNroMesRojo = nNroMesRojo + 1
	FROM #TMPCREDITOS A
		INNER JOIN CRICMACHYO_DIARIO..URIRCCMAE_3 B
			ON A.cNroDocIde = B.cnudoci
	WHERE B.CTIDOCI ='1'
		AND B.ctipper = '1'
		AND (B.NPORCAL0 != 100.00 OR CCLAFIN != 0)

	-- MES 5
	UPDATE A							--27986
	SET nNroMesRojo = nNroMesRojo + 1
	FROM #TMPCREDITOS A
		INNER JOIN CRICMACHYO_DIARIO..URIRCCMAE_4 B
			ON A.cNroDocIde = B.cnudoci
	WHERE B.CTIDOCI ='1'
		AND B.ctipper = '1'
		AND (B.NPORCAL0 != 100.00 OR CCLAFIN != 0)

	-- MES 6
	UPDATE A							--27986
	SET nNroMesRojo = nNroMesRojo + 1
	FROM #TMPCREDITOS A
		INNER JOIN CRICMACHYO_DIARIO..URIRCCMAE_5 B
			ON A.cNroDocIde = B.cnudoci
	WHERE B.CTIDOCI ='1'
		AND B.ctipper = '1'
		AND (B.NPORCAL0 != 100.00 OR CCLAFIN != 0)

	-- MES 7
	UPDATE A							--27986
	SET nNroMesRojo = nNroMesRojo + 1
	FROM #TMPCREDITOS A
		INNER JOIN CRICMACHYO_DIARIO..URIRCCMAE_6 B
			ON A.cNroDocIde = B.cnudoci
	WHERE B.CTIDOCI ='1'
		AND B.ctipper = '1'
		AND (B.NPORCAL0 != 100.00 OR CCLAFIN != 0)

	-- MES 8
	UPDATE A							--27986
	SET nNroMesRojo = nNroMesRojo + 1
	FROM #TMPCREDITOS A
		INNER JOIN CRICMACHYO_DIARIO..URIRCCMAE_7 B
			ON A.cNroDocIde = B.cnudoci
	WHERE B.CTIDOCI ='1'
		AND B.ctipper = '1'
		AND (B.NPORCAL0 != 100.00 OR CCLAFIN != 0)

	-- MES 9
	UPDATE A							--27986
	SET nNroMesRojo = nNroMesRojo + 1
	FROM #TMPCREDITOS A
		INNER JOIN CRICMACHYO_DIARIO..URIRCCMAE_8 B
			ON A.cNroDocIde = B.cnudoci
	WHERE B.CTIDOCI ='1'
		AND B.ctipper = '1'
		AND (B.NPORCAL0 != 100.00 OR CCLAFIN != 0)
--=======================================================
--DÍAS DE ATRAZO (CRÉDITOS VIGENTES), NRO DE CUOTAS PAGADAS
--=======================================================
	--MÁXIMO ATRAZO DE CADA CRÉDITO
	SELECT 
		A.cCodCtaCre, 
		nMaxDiaAtr = MAX(CASE WHEN nDiaVenCuo < 0 THEN 0 
							  ELSE nDiaVenCuo END), nNroCuoPag = COUNT(1)
	INTO #TMPMAXATR
	FROM #TMPCREDITOS A
		INNER JOIN KPYDPLANPAGCRE B
			ON A.cCodCtaCre = B.cCodCtaCre
				AND A.cCodUltPla = B.cCodPlaPag
	WHERE B.cCodEstCuo = 'P'
	GROUP BY A.ccodctacre


	--- PORMEDIO DE ATRASO DE CUOTAS PAGADAS
	SELECT	
	A.cCodCtaCre,
	NPRODIAATR = ROUND(SUM(	CASE 
					WHEN NDIAVENCUO < 0.00 THEN 0.00 
					ELSE NDIAVENCUO 
				END)/COUNT(cnumcuopla),0)
	INTO #TMPPROMEDIO
	FROM #TMPCREDITOS A
		INNER JOIN KPYDPLANPAGCRE C (NOLOCK)
				ON A.ccodctacre = C.ccodctacre
					AND A.ccodultpla = C.ccodplapag
	WHERE (CCODESTCUO = 'P' OR (CCODESTCUO = 'E' AND NDIAVENCUO > -(DATEDIFF(DD,GETDATE(),DATEADD(MM,1,GETDATE())))))
	GROUP BY A.ccodctacre

	--ACTUALIZAR CAMPOS
	UPDATE A
	SET A.nMaxDiaAtr = B.nMaxDiaAtr,
		A.nNroCuoPag = B.nNroCuoPag
	FROM #TMPCREDITOS A
		INNER JOIN #TMPMAXATR B
			ON A.cCodCtaCre = B.cCodCtaCre
	
	--ACTUALIZAR PROMEDIO DE DÍAS DE ATRASO
	UPDATE A
	SET A.NPRODIAATR = B.NPRODIAATR
	FROM #TMPCREDITOS A
		INNER JOIN #TMPPROMEDIO B
			ON A.cCodCtaCre = B.cCodCtaCre

--=======================================================
--NRO DE IFIS INCLUYENDO LA CAJA
--=======================================================
	UPDATE A
	SET A.nNroIfis = ISNULL(B.nNumEntCre,0) + 1
	FROM #TMPCREDITOS A
		INNER JOIN CRICMACHYO_DIARIO..CRIDInfCreCon B
			ON A.cCodSbs = B.cCodSbs


--asignando evaluación
	UPDATE A
	SET A.nnumevames = B.nNumEvaMes
	FROM #TMPCREDITOS A
		INNER JOIN KpyDEvaSolici B
			ON A.ccodsolcre = B.cCodSolCre


--EXCEDENTE MENOS CUOTA

SELECT * FROM #TMPCREDITOS
-- 160,053

SELECT * FROM KPYMEVACLIENT
SELECT * FROM KpyMEvaSolCre


SELECT 	
	DISTINCT a.nNumEvaMes, nExcNet = ISNULL(A.nExeNetCma,A.nCuoIngRea)
INTO #TMPEXCEDENTE		-- DROP TABLE #TMPEXCEDENTE
FROM #TMPCREDITOS C
	INNER JOIN KPYMEVACLIENT B
		ON C.nNumEvaMes = B.nNumEvaMes
	INNER JOIN KpyMEvaSolCre A
		ON A.nNumEvaMes = C.nNumEvaMes

--==============================================================
--CÁLCULO DE EXCEDENTE
--==============================================================

SELECT B.cCodCliente, C.cCodCtaCre,B.cCodUltPla,cNumCuoPla=MIN(C.cNumCuoPla)
INTO #CURCUOPEN			-- drop table #CURCUOPEN
FROM KPYMCRECONVEN A
	INNER JOIN GENMCreCli B
		ON A.cCodCtaCre = B.cCodCtaCre 
	INNER JOIN KPYDPlanPagCre C
		ON A.cCodCtaCre = C.cCodCtaCre 
			AND B.cCodUltPla = C.cCodPlaPag 
			AND C.cCodClaCuo = 'NO'
			AND C.cCodEstCuo = 'E'
	--CRUZAR CLIENTES
	INNER JOIN #TMPCLIENTES D
		ON B.cCodCliente = D.cCodCliente
WHERE  A.cEstCreCon = 'F'
GROUP BY B.cCodCliente, C.cCodCtaCre,B.cCodUltPla


SELECT	E.cCodCliente,C.cCodCtaCre,A.cCodTipMon ,
		nMonCuo=C.nMonCapPro+C.nMonIntPro+SUM(ISNULL(D.nMonGasGen,0.00))
INTO #CURCUOTAS				-- DROP TABLE #CURCUOTAS
FROM #CURCUOPEN E
	INNER JOIN KPYMCRECONVEN A
		ON E.cCodCtaCre = A.cCodCtaCre 
	INNER JOIN KPYDPlanPagCre C
		ON A.cCodCtaCre = C.cCodCtaCre 
			AND E.cCodUltPla = C.cCodPlaPag 
			AND E.cNumCuoPla = C.cNumCuoPla 
			AND C.cCodClaCuo = 'NO'
			AND C.cCodEstCuo = 'E'
	LEFT JOIN HIPDGasGenCuo D
		ON A.cCodCtaCre = D.cCodCtaCre
			AND E.cCodUltPla = D.cCodPlaPag
			AND E.cNumCuoPla = D.cNumCuoPla
			AND D.cCodClaCuo = 'NO'
GROUP BY E.cCodCliente,C.cCodCtaCre,A.cCodTipMon,C.nMonCapPro,C.nMonIntPro
	

SELECT cCodCliente, cCodCtaCre, Cuota_CMAC = SUM(nMonCuo)
INTO #TMPCUOCLI				-- DROP TABLE #TMPCUOCLI
FROM #CURCUOTAS
--where cCodCliente = '107021598637'
GROUP BY cCodCliente, cCodCtaCre


--TIPO DE INGRESOS Y EXCEDENTE

-- SELECT * FROM #TMPCREDITOS

SELECT	DISTINCT
		A.*, 
		I.cCodTipGar, I.nMonTasGar,	nPorCobGar,
		H.cNomPerson,
		TIPO_INGRESO = ISNULL(B.CDESINGDEU, 'OTRO'),		
		D.cDesOficin,
		E.cDesProCre, 
		E.cDesSubCre,
		G.cDesZona,
		EXCEDENTE_Eval = ISNULL(C.nExcNet,0),
		J.Cuota_CMAC,
		EXCEDENTE_NETO = ISNULL(C.nExcNet,0), -- J.Cuota_CMAC,
		BB.cDirCliente,	CC.cNomDistri, 
		EE.cNomProvin,	DD.cNomDepart,	Email = A.cCorEleCli,	TelPer = A.cNroTelPer
INTO #curTab10				-- drop taBLE #curTab10
FROM #TMPCREDITOS A					--166681
	INNER JOIN GENTOficinas D
		ON A.cCodOficin = D.cCodOficin
	inner join gentofizonas F
		ON D.cCodOficin = F.cCodOficin
			AND lEstZonOfi = 1
	inner join gentzonas G
		ON F.nCodZona = G.nCodZona
			and G.lConEstado = 1
	INNER JOIN SIPMPersonal H
		ON A.cCodUsuAna = H.cCodPerson
	INNER JOIN KPYTSubTipCre E
		ON E.CCODTIPCRE IN ('02','13')
			AND A.cCodProduc = E.cCodProduc
			AND A.cCodSubPro = E.cCodSubPro
			AND E.lEstado = 1
	INNER JOIN #TMPCUOCLI J
		ON A.cCodCliente = J.cCodCliente
			AND A.cCodCtaCre = J.cCodCtaCre
	LEFT JOIN KPYDGARLINCRE I
		ON A.cCodLinCre = I.cCodLinCre
	LEFT JOIN KpyDIngDeuInt B		--173317
		ON A.NNUMEVAMES = B.nNumEvaMes
			--AND B.CDESINGDEU = 'BOLETAS DE PAGO'
			--AND B.cCodRelCta = 'T'
	LEFT JOIN #TMPEXCEDENTE C
		ON A.NNUMEVAMES = C.NNUMEVAMES
--WHERE A.cCodCliente = '107021598637'
	inner join CMACHYOCLI_TARDE..CLIMDirecc BB
		on A.cCodCliente = BB.cCodCliente
	INNER JOIN GENTDistrito CC
		ON BB.CCODDEPART = CC.CCODDEPART
			AND BB.cCodProvin = CC.cCodProvin
			AND BB.cCodDistri = CC.cCodDistri
	inner join gentDepartame DD
		ON BB.CCODDEPART = DD.CCODDEPART
	inner join gentprovincia EE
		ON BB.cCodDepart = EE.cCodDepart
			AND BB.cCodProvin = EE.cCodProvin
WHERE BB.lEstDirecc = 1
	AND BB.bDirPredet = 1
ORDER BY A.cCodCliente
		--325592

/*

SELECT * FROM #curTab10

SELECT 
	cCodCliente
FROM #curTab10
*/


SELECT  
	A.cCodCliente , SBSConyugue = ISNULL(CC.cCodSbs,''), 
	CodConyugue = ISNULL(P.cCodConyug,'')		
INTO #curConyugue		-- DROP TABLE #curConyugue
FROM #curTab10 A
	INNER JOIN CMACHYOCLI.dbo.CLIMPERNAT P					
		ON P.cCodCliente = A.cCodCliente
			AND P.cCodConyug IS NOT NULL	
	INNER JOIN CMACHYOCLI.DBO.[CLIMCLIENTES] CC
		ON CC.cCodCliente = P.cCodConyug
ORDER BY A.cCodCliente

-- SELECT * FROM #curConyugue

SELECT   
	A.CCODSBS, A.CMESPRO, A.NCANENT, A.CCLAFIN
INTO #curSBS00		-- DROP TABLE #curSBS00 
FROM CRICMACHYO_DIARIO.dbo.urirccmae A
	INNER JOIN #curConyugue B
		ON B.SBSConyugue = A.CCODSBS
ORDER BY A.CCODSBS 	

CREATE NONCLUSTERED INDEX #curSBS00_CCODSBS_IXN ON #curSBS00 (CCODSBS)

SELECT DISTINCT  A.CCODSBS, A.CMESPRO, A.NCANENT, A.CCLAFIN
INTO #curSBS01		-- DROP TABLE #curSBS01
FROM #curSBS00 A

CREATE NONCLUSTERED INDEX #curSBS01_CCODSBS_IXN ON #curSBS01 (CCODSBS)

-- SELECT * FROM #curSBS01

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
INTO #curSBS02		-- DROP TABLE #curSBS02
FROM #curSBS01 A
ORDER BY A.CCODSBS

/*
SELECT * FROM #curSBS02
SELECT * FROM #curConyugue
*/

SELECT 
	A.cCodCliente, A.SBSConyugue, A.CodConyugue,
	B.*
INTO #curConyugue00				-- DROP TABLE #curConyugue00
FROM #curConyugue A
	INNER JOIN #curSBS02 B	
		ON B.CCODSBS = A.SBSConyugue
ORDER BY A.cCodCliente

-- SELECT * FROM #curConyugue00


SELECT 
	A.*,
	CodigoConyugue = ISNULL(B.CodConyugue,''), 
	NroEntidades = ISNULL(B.NumEnt,''), Calificacion = ISNULL(B.Calif,'')
INTO #curTab11				-- DROP TABLE #curTab11
FROM #curTab10 A
	LEFT JOIN #curConyugue00 B
		ON B.cCodCliente = A.cCodCliente
ORDER BY A.cCodCliente

-- 1,236

-- SELECT * FROM #curTab11

SELECT 
	A.cCodCliente, NroDocIde = A.cNroDocIde, A.cNroTelPer,
	A.cDirCliente, A.cNomDistri, A.cNomProvin, A.cNomDepart, A.Email,
	B.cApePat, B.cApeCas, B.cApeMat, B.cNombre, A.cNomCliente,
	A.nNumCuoApr, A.nNroCuoPag, 
	/*
	Porcentaje = 
	(CAST(A.nNroCuoPag AS DECIMAL (6,4)) / 
	CAST( (CASE WHEN A.nNumCuoApr = 0 THEN 1 ELSE A.nNumCuoApr END) 
		AS DECIMAL(6,4)) ) * 100,
	*/
	A.[EXCEDENTE_NETO], A.nNroIfis, A.nNroMesRojo,
	A.Calificacion, A.cNomPerson, A.cDesOficin	
INTO #curTab12				-- DROP TABLE #curTab12
FROM #curTab11 A
	INNER JOIN CMACHYOCLI.dbo.CLIMPERNAT B 
	ON A.cCodCliente = B.cCodCliente
WHERE 
	Calificacion IN ('NORMAL','')
	AND nNroIfis <= 2

	/*
	(CAST(A.nNroCuoPag AS DECIMAL (6,4)) / CAST(A.nNumCuoApr AS DECIMAL(6,4)) ) * 100
	>= 20
	AND A.[EXCEDENTE_NETO] >= 150
	
	AND A.nNroMesRojo = 0
	*/
	

-- 1,272

/*

SELECT * FROM #curTab12
WHERE cCodCliente = '107016480877'

*/

SELECT 
	DISTINCT 
	cCodCliente, NroDocIde, cNroTelPer, cDirCliente, cNomDistri, cNomProvin,
	cNomDepart, Email, cApePat, ApeMat = CONCAT(cApeMat, cApeCas),
	cNombre, cNomCliente, nNumCuoApr,
	nNroCuoPag, --Porcentaje, 
	EXCEDENTE_NETO, nNroIfis, nNroMesRojo, 
	cNomPerson, cDesOficin
--INTO #curTab13				-- DROP TABLE #curTab13
FROM #curTab12


/*

SELECT 
	*
FROM #curTab13
WHERE cCodCliente = '107026398575' --'107013194999' --'107011021790' --'107010230764'

*/

SELECT 
	NroDocIde, cApePat, ApeMat = CONCAT(cApeMat, cApeCas), cNombre,
	cDirCliente, cNomDistri, cNomProvin, cNomDepart, cNroTelPer,
	cNomPerson, cDesOficin
FROM #curTab13
WHERE cCodCliente NOT IN (
							SELECT 
								cCodCliente
							FROM #curTab13
							GROUP BY cCodCliente
							HAVING COUNT(cCodCliente) > 1						
						)


SELECT 
	cCodCliente, COUNT(cCodCliente)
FROM #curTab13
GROUP BY cCodCliente
HAVING COUNT(cCodCliente) > 1
ORDER BY COUNT(cCodCliente) DESC



-- SELECT TOP 10 * FROM CMACHYOCLI.dbo.CLIMPERNAT


		--select * from SIPDAseNegPer

		--agergar
		------------------
		--monto de cuota (ya está)
		--garantía (tipo)
		--monto de cobertura (evaluación)
		--Titular o Aval
		--Categoría del asesor

--SELECT *
--FROM KPYDGARLINCRE
--WHERE cCodLinCre = '1080000005'



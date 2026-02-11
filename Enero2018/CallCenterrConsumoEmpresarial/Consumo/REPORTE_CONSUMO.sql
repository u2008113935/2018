

SELECT	B.cCodCliente,
		A.ccodctacre,	A.cCodSolCre,	A.cCodOficin, 
		A.cCodProduc,	A.cCodSubPro,	A.nMonCapDes, 
		A.nMonCapPag,	A.nNumCuoApr,	A.dFecDesCre,
		A.nTasIntCom,	A.cCodUsuAna,	B.cCodUltPla,
		C.cNomCliente,	C.cNroDocIde,   nNroMesRojo = 0,
		nMaxDiaAtr = 0, nNroCuoPag = 0,	nNroIfis = 0,
		cCodSbs = CAST('' AS CHAR(10)),	B.cCodLinCre,
		nNumEvaMes = 0, NPRODIAATR = 0, A.cCodConven
INTO #TMPCREDITOS		--drop table #TMPCREDITOS
FROM KPYMCRECONVEN A				--166449	166681
	INNER JOIN GENMCreCli B
		ON A.cCodCtaCre = B.cCodCtaCre
--aqui
	INNER JOIN CMACHYOCLI..climclientes C
		ON B.ccodcliente = C.ccodcliente
	INNER JOIN CMACHYOCLI..climpernat D
		ON C.ccodcliente = D.ccodcliente
WHERE A.cEstCreCon = 'F'
	AND A.cCodTipMon = '1'
	AND A.cCodTipCre = '03'
	
CREATE CLUSTERED INDEX #TMPCREDITOS_ccodctacre ON #TMPCREDITOS(ccodctacre)
CREATE NONCLUSTERED INDEX #TMPCREDITOS_cCodSolCre ON #TMPCREDITOS(cCodSolCre)
CREATE NONCLUSTERED INDEX #TMPCREDITOS_cNroDocIde ON #TMPCREDITOS(cNroDocIde)
CREATE NONCLUSTERED INDEX #TMPCREDITOS_cCodCliente ON #TMPCREDITOS(cCodCliente)

--LISTADO DE CLIENTES EN TOTAL
SELECT DISTINCT cCodCliente
INTO #TMPCLIENTES			-- drop table #TMPCLIENTES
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
--CALIFICACIÓN EN LOS ÚLTIMOS 6 MESES
--=======================================================
	--MARCAR CLIENTES SIN CALIFICACIÓN 100% NORMAL MES 1
	UPDATE A							--27986
	SET nNroMesRojo = nNroMesRojo + 1
	FROM #TMPCREDITOS A
		INNER JOIN CRICMACHYO_DIARIO..URIRCCMAE B
			ON A.cNroDocIde = B.cnudoci
	WHERE B.CTIDOCI ='1'
		AND B.ctipper = '1'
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

--=======================================================
--DÍAS DE ATRAZO (CRÉDITOS VIGENTES), NRO DE CUOTAS PAGADAS
--=======================================================
	--MÁXIMO ATRAZO DE CADA CRÉDITO
	SELECT A.cCodCtaCre, nMaxDiaAtr = MAX(CASE WHEN nDiaVenCuo < 0 THEN 0 ELSE nDiaVenCuo END), nNroCuoPag = COUNT(1)
	INTO #TMPMAXATR
	FROM #TMPCREDITOS A
		INNER JOIN KPYDPLANPAGCRE B
			ON A.cCodCtaCre = B.cCodCtaCre
				AND A.cCodUltPla = B.cCodPlaPag
	WHERE B.cCodEstCuo = 'P'
	group by A.ccodctacre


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
SELECT DISTINCT a.nNumEvaMes, nExcNet = ISNULL(A.nExeNetCma,A.nCuoIngRea)
INTO #TMPEXCEDENTE		--167073 --DROP TABLE #TMPEXCEDENTE
FROM KpyMEvaSolCre A
	INNER JOIN KPYMEVACLIENT B
		ON A.nNumEvaMes = B.nNumEvaMes
	INNER JOIN #TMPCREDITOS C
		ON A.nNumEvaMes = C.nNumEvaMes

--==============================================================
--CÁLCULO DE EXCEDENTE
--==============================================================
SELECT B.cCodCliente, C.cCodCtaCre,B.cCodUltPla,cNumCuoPla=MIN(C.cNumCuoPla)
INTO #CURCUOPEN --drop table #CURCUOPEN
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
INTO #CURCUOTAS 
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
	
SELECT cCodCliente, Cuota_CMAC = SUM(nMonCuo)
INTO #TMPCUOCLI
FROM #CURCUOTAS
--where cCodCliente = '107021598637'
GROUP BY cCodCliente




--TIPO DE INGRESOS Y EXCEDENTE
SELECT	A.*, 
		I.cCodTipGar, I.nMonTasGar,	nPorCobGar,
		H.cNomPerson,
		TIPO_INGRESO = ISNULL(B.CDESINGDEU, 'OTRO'),		
		D.cDesOficin,
		E.cDesProCre, 
		E.cDesSubCre,
		G.cDesZona,
		EXCEDENTE_Eval = ISNULL(C.nExcNet,0),
		J.Cuota_CMAC,
		EXCEDENTE_NETO = ISNULL(C.nExcNet,0) - J.Cuota_CMAC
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
		ON E.CCODTIPCRE = '03'
			AND A.cCodProduc = E.cCodProduc
			AND A.cCodSubPro = E.cCodSubPro
			AND E.lEstado = 1
	INNER JOIN #TMPCUOCLI J
		ON A.cCodCliente = J.cCodCliente
	LEFT JOIN KPYDGARLINCRE I
		ON A.cCodLinCre = I.cCodLinCre
	LEFT JOIN KpyDIngDeuInt B		--173317
		ON A.NNUMEVAMES = B.nNumEvaMes
			AND B.CDESINGDEU = 'BOLETAS DE PAGO'
			AND B.cCodRelCta = 'T'
	LEFT JOIN #TMPEXCEDENTE C
		ON A.NNUMEVAMES = C.NNUMEVAMES
--WHERE A.cCodCliente = '107021598637'
ORDER BY cCodCliente
		--325592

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



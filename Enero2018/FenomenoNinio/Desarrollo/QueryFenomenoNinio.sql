

--============================================================
-- EXTRAE FENOMENO DEL NIÑO
--============================================================

SELECT 
	DISTINCT A.cCtaCreRef AS cCodCtaCre, A.*
FROM KPYDCREREFINA A
	INNER JOIN KPYMCRECONVEN B 
		ON A.cCtaCreRef = B.cCodCtaCre
WHERE A.cMotCamPla = '2'
	AND A.cCodEstRef = 'R' 
	AND B.cEstCreCon IN ('F', 'H')
	--AND B.cCodRefina = 'N' --No debe estar refinanciado
	AND A.cIndPrePag = 'N' --NO PREPAGOS
	AND A.lIndRepFal = 0
	AND A.cCodMotExt IN ('002','003')

SELECT * FROM KPYTMOTCAMPLA

-- 314

-- Alertas
--==========================================================
--REPROGRAMADOS POR EL FENÓMENO DEL NIÑO, no cumple con lo establecido en Oficio SBS (6 meses)
--No cumple con Ofi. Mul 48079-2015-SBS.

--Créditos Reprogramados por el fenómeno del niño, no cumple con lo establecido en el Ofi. Mul 10250-2017-SBS. (plazo del crédito no debe exceder de 6 meses del crédito original)
--Además los créditos, fueron reprogramados como fenómeno del niño oficio 48079-2015-SBS, cuando este ya no se encuentra vigentes. Debe ser cambiado a oficio Múltiple 10250-2017-SBS (Código 003), vigentes desde el 16 de marzo del 2017.


--Se debe cambiar el periodo de ultima clasificación
--==========================================================

DECLARE @x_nTipCam NUMERIC(15,3) = (
									SELECT nTipCamFij
									FROM GENTTipCambio
									WHERE LEFT(CAST(dFecTipCam AS DATE),10) ='2018-01-01')
,@x_cCodFecMes CHAR(6) = '201712' --Para clasificación

SELECT 
	C.cCodCliente, c.cNomCliente, A.cCtaCreRef, D.cCodUltPla,
	nSalCre = CASE WHEN B.cCodTipMon = 1 THEN B.nMonCapDes - B.nMonCapPag 
				   ELSE (B.nMonCapDes - B.nMonCapPag) * @x_nTipCam 
		      END,
	B.cCodTipMon, B.cCodOficin, B.cCodTipCre, A.cCodMotExt, A.dFecModCta, A.dFecGenCre,
	A.dFecDesCre, F.cDesOficin, cCodPlaAnt = '00' + CAST(D.cCodUltPla - 1 AS CHAR(1))
-- INTO #CURRepro				-- DROP TABLE #CURRepro
FROM KPYDCreRefina A
	INNER JOIN KPYMCRECONVEN B
		ON A.cCtaCreRef = B.cCodCtaCre
	INNER JOIN GENMCreCli D
		ON A.cCtaCreRef = D.cCodCtaCre
	INNER JOIN CMACHYOCLI_MANIANA.DBO.CLIMClientes C
		ON D.cCodCliente = C.cCodCliente
	INNER JOIN KPYTMotRepExt E
		ON A.cCodMotExt = E.cCodMotExt
	INNER JOIN GENTOficinas F
		ON B.cCodOficin = F.cCodOficin
WHERE 
	A.cMotCamPla = '2'
	AND A.cCodEstRef = 'R'	 
	AND B.cEstCreCon IN ('F','H')
	AND A.cIndPrePag = 'N' 
	AND A.lIndRepFal = 0
	AND A.cCodMotExt IN ('002', '003')
ORDER BY A.dFecModCta

--SELECT * FROM KPYDCreRefina
--SELECT * FROM KPYTMotRepExt

--==========================================================
--Extrae vencimiento anterior
SELECT 
	A.cCodCtaCre, A.cCodPlaPag, MAX(dFecVenPag) AS dFecVenAnt
INTO #CURPlanAnterior
FROM KPYDPLANPAGCRE A
	INNER JOIN #CURRepro B
		ON A.cCodCtaCre = B.cCtaCreRef
		AND A.cCodPlaPag = B.cCodPlaAnt
GROUP BY A.cCodCtaCre, A.cCodPlaPag

--Extrae vencimiento del crédito actual
SELECT A.cCodCtaCre, A.cCodPlaPag, MAX(dFecVenPag) AS dFecVenAct
INTO #CURPlanActual
FROM KPYDPLANPAGCRE A
	INNER JOIN #CURRepro B
		ON A.cCodCtaCre = B.cCtaCreRef
		AND A.cCodPlaPag = B.cCodUltPla
GROUP BY A.cCodCtaCre, A.cCodPlaPag

SELECT 
	C.cCodCliente AS [Código cliente],
	C.cNomCliente AS [Nombre cliente],
	C.cCtaCreRef AS [Código crédito],
	C.nSalCre AS [Saldo],
	d.cDesCorta AS [Tipo crédito],
	CAST(dFecVenAnt AS DATE) [Vencimiento anterior],
	CAST(dFecVenAct AS DATE) AS [Vencimiento final],
	DATEDIFF(MM, dFecVenAnt, dFecVenAct) AS [Nro meses],
	G.cDesQueCarF AS [Clasificación],
	C.cDesOficin AS [Oficina],
	CAST(dFecModCta AS DATE)AS [Fecha modificación],
	C.cCodMotExt 
INTO #CURReproFen
FROM #CURPlanAnterior A
	INNER JOIN #CURPlanActual B
		ON A.cCodCtaCre = B.cCodCtaCre
	INNER JOIN #CURRepro C
		ON A.cCodCtaCre = C.cCtaCreRef
	INNER JOIN KPYTTipCredit D
		ON C.cCodTipCre = D.cCodTipCre
	LEFT JOIN [HYO00426].SOFCMACHYO_RIESGOS.DBO.URIMdetcartera G
		ON A.cCodCtaCre = G.cCodCtaCre
		ANd G.cCodFecMes = @x_cCodFecMes


SELECT * FROM #CURReproFen
WHERE [Nro meses] > 6


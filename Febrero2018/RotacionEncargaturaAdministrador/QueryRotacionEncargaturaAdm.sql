

SELECT 
	A.cCodPerson, P.cNomPerson,
	R.cDesAreaCmac, UltimoCargo = B.cDesCarPer,
	--A.cCodDetAscR, A.lVigAscRot, A.lActAscRot, 
	A.cCodAscRot, ET.cDesAscRot,
	FechaIniAscRot = LEFT(CAST(A.dIniAscRot AS DATE),10),
	FechaFinAscRot = LEFT(CAST(A.dFinAscRot AS DATE),10), 
	A.nDiasAscRot, --A.cCodGruPer, 
	A.cCodOficin, Oficina = O1.cDesOficin,
	A.cCodOfiOri, Oficina = O2.cDesOficin
FROM SIPDASCROTPER A
	INNER JOIN [sipmpersonal] P
		ON P.cCodPerson = A.cCodPerson
	INNER JOIN SIPTAreaCmac R
		ON R.cCodAreaCmac = A.cCodAreaCmac 
		AND R.lConEstado = '1'
	INNER JOIN SIPTCARGOPER B
		ON B.cCodGruPer = A.cCodGruPer 
	INNER JOIN [GENTOficinas] O1 
		ON O1.cCodOficin = A.cCodOficin 
		AND O1.lConEstado = '1'	
	INNER JOIN [GENTOficinas] O2 
		ON O2.cCodOficin = A.cCodOfiOri
		AND O2.lConEstado = '1'	
	INNER JOIN SIPTEstAscRot ET
		ON ET.cCodAscRot = A.cCodAscRot
		AND ET.lConEstado = '1'
WHERE 
	A.cCodAreaCmac = 'ADM'
	AND A.cCodGruPer = 'ADM' 
	AND A.dIniAscRot >= '2018-01-01'
ORDER BY A.dIniAscRot




SELECT TOP 10 * FROM SIPADAscRotPer
SELECT TOP 10 * FROM SIPDAscRotPer
SELECT TOP 10 * FROM SIPDPagEncPer

SELECT TOP 10 * FROM SIPADAscRotPer
SELECT TOP 10 * FROM SIPDAscRotPer
SELECT TOP 10 * FROM SIPDComTipAge
SELECT TOP 10 * FROM SIPDConDatPer
SELECT TOP 10 * FROM SIPTEstAscRot
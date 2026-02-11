


SELECT 	
	C.cCodCliente, P.cCodSexo,
	CRE.cCodCtaCre, CRE.dFecDesCre,
	B.cDirCliente, B.cDirCliRef, B.bDirPredet, B.cCodConDom,G.cDesConDom, 
	DE.cNomDepart, PR.cNomProvin,DI.cNomDistri,
	B.cCodDepart, B.cCodProvin, B.cCodDistri,
	C.*
FROM [HYO00402].SOFCMACHYO_DIARIO_MANIANA.dbo.KPYMCRECONVEN CRE
	INNER JOIN [HYO00402].SOFCMACHYO_DIARIO_MANIANA.dbo.[GENMCRECLI] CLI 
		ON CLI.cCodCtaCre = CRE.cCodCtaCre
	INNER JOIN [HYO00402].CMACHYOCLI_MANIANA.dbo.[CLIMCLIENTES] C  
		ON C.cCodCliente = CLI.cCodCliente		 
	LEFT JOIN HYO00402.CMACHYOCLI_MANIANA.dbo.CLIMPERNAT P 
		ON P.cCodCliente = C.cCodCliente
	INNER JOIN [HYO00402].CMACHYOCLI_MANIANA.dbo.ClimDirecc B
		ON B.cCodCliente = C.cCodCliente
	INNER JOIN [HYO00402].SOFCMACHYO_DIARIO_MANIANA.dbo.GENTDepartame DE
		ON DE.cCodDepart = B.cCodDepart
	INNER JOIN [HYO00402].SOFCMACHYO_DIARIO_MANIANA.dbo.GENTProvincia PR
		ON PR.cCodProvin = B.cCodProvin 
		AND PR.cCodDepart = B.cCodDepart
	INNER JOIN [HYO00402].SOFCMACHYO_DIARIO_MANIANA.dbo.GENTDistrito DI
		ON DI.cCodDistri = B.cCodDistri 
		AND DI.cCodDepart=B.cCodDepart	
		AND DI.cCodProvin=B.cCodProvin 	
	INNER JOIN GENTConDomici G
		ON G.cCodConDom = B.cCodConDom
		AND G.lConEstado = '1'	
WHERE C.cCodCliente = '107021725938'


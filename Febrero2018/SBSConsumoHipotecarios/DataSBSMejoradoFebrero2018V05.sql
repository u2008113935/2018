
USE SOFCMACHYO_201712

---===========================================SOLO PARA CREDITOS CONSUMO====================================

Select  A.nNumEvaMes, G.cCodCliente,cCodSolCre = IsNull(EVA.cCodSolCre,''),A.dFecEvaCre,est='CONS',C.cCodTipCre+C.cCodProduc+C.cCodSubPro AS TIPOCREDITO
INTO #TOTAL
   From KpyMEvaClient A  
    Inner Join KpyDEvaSolici EVA  
     On A.nNumEvaMes = EVA.nNumEvaMes   
    Inner join KpyMEvaSolCre B   
     On EVA.nNumEvaMes = B.nNumEvaMes   
    Left Join KPYMCRECONVEN C  
     On EVA.cCodSolcre = C.cCodSolCre 
    INNER JOIN GENMCreCli G
	 ON C.cCodCtaCre=G.cCodCtaCre 
WHERE C.cCodTipCre+C.cCodProduc+C.cCodSubPro IN ('030214','030215','030301','030302','030303','030304','030305','030306','030307','030308',
                                           '030309','030310','030311','030312','030313','030314','030315','030414','030513','031316','042410',
                                           '042411','042409','042509','040101','040102','040103','040204','040205','040206','042307','042308',
                                           '042309','042412','042513','042514','042515')
AND C.cEstCreCon IN ('F','H','I') 

UNION 


Select  A.nNumEvaMes, G.cCodCliente,cCodSolCre = IsNull(EVA.cCodSolCre,''),A.dFecEvaCre,est='EMPRE',C.cCodTipCre+C.cCodProduc+C.cCodSubPro
--INTO #TOTAL
   From KpyMEvaClient A  
    Inner Join KpyDEvaSolici EVA  
     On A.nNumEvaMes = EVA.nNumEvaMes   
    Inner join KpyMEvaSolMes B   
     On EVA.nNumEvaMes = B.nNumEvaMes   
    Left Join KPYMCRECONVEN C  
     On EVA.cCodSolcre = C.cCodSolCre 
    INNER JOIN GENMCreCli G
	 ON C.cCodCtaCre=G.cCodCtaCre 
WHERE C.cCodTipCre+C.cCodProduc+C.cCodSubPro IN ('030214','030215','030301','030302','030303','030304','030305','030306','030307','030308',
                                           '030309','030310','030311','030312','030313','030314','030315','030414','030513','031316','042410',
                                           '042411','042409','042509','040101','040102','040103','040204','040205','040206','042307','042308',
                                           '042309','042412','042513','042514','042515')
AND C.cEstCreCon IN ('F','H','I') 




-- 

--	SELECT * FROM #TOTAL WHERE CCODSOLCRE = '0120076822'

--SELECT CCODSOLCRE,* FROM  KPYMCRECONVEN WHERE CCODCTACRE = '107002101004012668'

--	SELECT * FROM #TOTAL WHERE cCodSolCre = '0120076822'





--====================================INGRESOS==evaluacion consumo=============================================================

SELECT  A.nNumEvaMes,A.cCodCliente,A.cCodSolCre,A.dFecEvaCre ,INGRESOS=ISNULL(SUM(B.nMonIngDeu),0),
			nCodDetCon =CASE 
				WHEN NCODDETCON IS NULL THEN 0
				WHEN cDesIngDeu  LIKE '%honorario%' and isnull(NCODDETCON,0) not in ('2','3') THEN 2
				WHEN cDesIngDeu  LIKE '%BOLETAS DE PAGO%' and isnull(NCODDETCON,0) not in ('1') THEN 1
				WHEN cDesIngDeu  LIKE '%BOLETAS DE PAGOS%' and isnull(NCODDETCON,0) not in ('1') THEN 1
				WHEN cDesIngDeu  LIKE '%BOLETA DE PAGO%' and isnull(NCODDETCON,0) not in ('1') THEN 1
				WHEN cDesIngDeu  LIKE '%BOLETA CONYUGUE%' and isnull(NCODDETCON,0) not in ('1') THEN 1
				ELSE NCODDETCON 
			end,A.est,cDesIngDeu--,B.cCodRelCta
INTO #RVA_ING
FROM #TOTAL a
	LEFT JOIN  KpyDIngDeuInt b
		ON a.nNumEvaMes=b.nNumEvaMes
			AND   cTipIngDeu='I' 
			AND 
			CASE 
				WHEN NCODDETCON IS NULL THEN 0
				 WHEN cDesIngDeu  LIKE '%honorario%' and isnull(NCODDETCON,0) not in ('2','3') THEN 2
				WHEN cDesIngDeu  LIKE '%BOLETAS DE PAGO%' and isnull(NCODDETCON,0) not in ('1') THEN 1
				WHEN cDesIngDeu  LIKE '%BOLETAS DE PAGOS%' and isnull(NCODDETCON,0) not in ('1') THEN 1
				WHEN cDesIngDeu  LIKE '%BOLETA DE PAGO%' and isnull(NCODDETCON,0) not in ('1') THEN 1
				WHEN cDesIngDeu  LIKE '%BOLETA CONYUGUE%' and isnull(NCODDETCON,0) not in ('1') THEN 1
				 else NCODDETCON 
			end IN ('0','1','2','3','4','5','6','7','8')
GROUP BY A.nNumEvaMes,cCodCliente,A.cCodSolCre,A.dFecEvaCre,CASE 
				WHEN NCODDETCON IS NULL THEN 0
				WHEN cDesIngDeu  LIKE '%honorario%' and isnull(NCODDETCON,0) not in ('2','3') THEN 2
				WHEN cDesIngDeu  LIKE '%BOLETAS DE PAGO%' and isnull(NCODDETCON,0) not in ('1') THEN 1
				WHEN cDesIngDeu  LIKE '%BOLETAS DE PAGOS%' and isnull(NCODDETCON,0) not in ('1') THEN 1
				WHEN cDesIngDeu  LIKE '%BOLETA DE PAGO%' and isnull(NCODDETCON,0) not in ('1') THEN 1
				WHEN cDesIngDeu  LIKE '%BOLETA CONYUGUE%' and isnull(NCODDETCON,0) not in ('1') THEN 1
				 else NCODDETCON 
			end,A.est,cDesIngDeu--,B.cCodRelCta

--SELECT * 
--FROM KpyDIngDeuInt
--WHERE nNumEvaMes = 719450

-- SELECT * FROM #TOTAL WHERE cCodSolCre = '0120052221'
-- SELECT * FROM #RVA_ING WHERE cCodSolCre = '0020091514'
 
 SELECT est,nNumEvaMes,cCodCliente,cCodSolCre,dFecEvaCre,INGRESOS_DECLARADOS=SUM(INGRESOS)
 INTO #INGRESOS_DECLARADOS
 FROM #RVA_ING
 WHERE CASE 
				WHEN NCODDETCON IS NULL THEN 0
				 WHEN cDesIngDeu  LIKE '%honorario%' and isnull(NCODDETCON,0) not in ('2','3') THEN 2
				WHEN cDesIngDeu  LIKE '%BOLETAS DE PAGO%' and isnull(NCODDETCON,0) not in ('1') THEN 1
				WHEN cDesIngDeu  LIKE '%BOLETAS DE PAGOS%' and isnull(NCODDETCON,0) not in ('1') THEN 1
				WHEN cDesIngDeu  LIKE '%BOLETA DE PAGO%' and isnull(NCODDETCON,0) not in ('1') THEN 1
				WHEN cDesIngDeu  LIKE '%BOLETA CONYUGUE%' and isnull(NCODDETCON,0) not in ('1') THEN 1
				 else NCODDETCON 
			end IN ('0','1','2','3','4','5','7','6','8')
 GROUP BY nNumEvaMes,cCodCliente,cCodSolCre,dFecEvaCre,est


  SELECT est,nNumEvaMes,cCodCliente,cCodSolCre,dFecEvaCre,INGRESOS_SUSTENTADOS=SUM(INGRESOS)
 INTO #INGRESOS_SUSTENTADOS
 FROM #RVA_ING
 WHERE CASE 
				WHEN NCODDETCON IS NULL THEN 0
				WHEN cDesIngDeu  LIKE '%honorario%' and isnull(NCODDETCON,0) not in ('2','3') THEN 2
				WHEN cDesIngDeu  LIKE '%BOLETAS DE PAGO%' and isnull(NCODDETCON,0) not in ('1') THEN 1
				WHEN cDesIngDeu  LIKE '%BOLETAS DE PAGOS%' and isnull(NCODDETCON,0) not in ('1') THEN 1
				WHEN cDesIngDeu  LIKE '%BOLETA DE PAGO%' and isnull(NCODDETCON,0) not in ('1') THEN 1
				WHEN cDesIngDeu  LIKE '%BOLETA CONYUGUE%' and isnull(NCODDETCON,0) not in ('1') THEN 1
				 else NCODDETCON 
			end  IN ('1','2','3')
 GROUP BY nNumEvaMes,cCodCliente,cCodSolCre,dFecEvaCre,est


 --SELECT est,nNumEvaMes,cCodCliente,cCodSolCre,dFecEvaCre,INGRESOS_DECLARADOS=SUM(INGRESOS)

 --SELECT nCodDetCon,* 
 --FROM #RVA_ING
 --WHERE cCodSolCre = '0020031289'
	--AND nCodDetCon IN ('1','2','3')
 --GROUP BY nNumEvaMes,cCodCliente,cCodSolCre,dFecEvaCre,est


 --	SELECT * FROM #INGRESOS_DECLARADOS WHERE cCodSolCre = '0020031289'
 
 SELECT est,nNumEvaMes,cCodCliente,cCodSolCre,dFecEvaCre,INGRESOS_OTROS=SUM(INGRESOS)
 INTO #INGRESOS_OTROS
 FROM #RVA_ING
 WHERE CASE 
				WHEN NCODDETCON IS NULL THEN 0
				 WHEN cDesIngDeu  LIKE '%honorario%' and isnull(NCODDETCON,0) not in ('2','3') THEN 2
				WHEN cDesIngDeu  LIKE '%BOLETAS DE PAGO%' and isnull(NCODDETCON,0) not in ('1') THEN 1
				WHEN cDesIngDeu  LIKE '%BOLETAS DE PAGOS%' and isnull(NCODDETCON,0) not in ('1') THEN 1
				WHEN cDesIngDeu  LIKE '%BOLETA DE PAGO%' and isnull(NCODDETCON,0) not in ('1') THEN 1
				WHEN cDesIngDeu  LIKE '%BOLETA CONYUGUE%' and isnull(NCODDETCON,0) not in ('1') THEN 1
				 else NCODDETCON 
			end  IN ('9')
 GROUP BY nNumEvaMes,cCodCliente,cCodSolCre,dFecEvaCre,est
 

 --	SELECT * FROM #INGRESOS_OTROS WHERE cCodSolCre = '0120076822'
 ---46423
 ---34052
 SELECT A.est,A.nNumEvaMes,A.cCodCliente,A.cCodSolCre,A.dFecEvaCre,INGRESOS_DECLARADOS,INGRESOS_OTROS=ISNULL((INGRESOS_OTROS),0),	
		INGRESOS_SUSTENTADOS = ISNULL(INGRESOS_SUSTENTADOS,0)
 INTO #INGRE_TOTAL
 FROM #INGRESOS_DECLARADOS A
	LEFT JOIN #INGRESOS_OTROS B
		ON A.nNumEvaMes=B.nNumEvaMes
	LEFT JOIN #INGRESOS_SUSTENTADOS C
		ON A.nNumEvaMes=C.nNumEvaMes
 --WHERE A.nNumEvaMes='1086632'

 -- DROP TABLE #INGRE_TOTAL

 -- SELECT * FROM #INGRE_TOTAL  WHERE cCodSolCre = '0120076822'

-- SELECT * FROM #INGRESOS_DECLARADOS A where ccodsolcre ='0020031289'
 
 
 
 
 -----=======================DEUDAS============================================================
 
SELECT A.est,A.nNumEvaMes,A.cCodCliente,A.cCodSolCre,A.dFecEvaCre ,DEUDAS=ISNULL(SUM(B.nMonIngDeu),0),TIPOCREDITO
INTO #DEUDAS
FROM #TOTAL a
	LEFT JOIN  KpyDIngDeuInt b
		on a.nNumEvaMes=b.nNumEvaMes
			and cTipIngDeu='D' 
GROUP BY A.nNumEvaMes,cCodCliente,A.cCodSolCre,A.dFecEvaCre,A.est,TIPOCREDITO
 

-- select *  from #DEUDAS where cCodSolCre = '0120076822'

 
 --  drop table #INGRE_INFE

 SELECT b.est,b.nNumEvaMes,b.cCodCliente,b.cCodSolCre,b.dFecEvaCre,INGRESOS_DECLARADOS = isnull(INGRESOS_DECLARADOS,0.00),INGRESOS_OTROS = ISNULL(INGRESOS_OTROS,0.00),DEUDAS=ISNULL((DEUDAS),0),TIPOCREDITO,
		INGRESOS_SUSTENTADOS = ISNULL(INGRESOS_SUSTENTADOS,0)
 INTO #INGRE_INFE
 FROM #DEUDAS B
 LEFT JOIN #INGRE_TOTAL A
 ON A.nNumEvaMes=B.nNumEvaMes
 
 -- SELECT * FROM #INGRE_INFE  WHERE cCodSolCre = '0120076822'
 
  
 SELECT est,nNumEvaMes,cCodCliente,cCodSolCre,
		INGRESOS_DECLARADOS,
		FECHA_DECLARADOS=dFecEvaCre,
		INGRESOS_SUSTENTADOS,
		FECHA_SUSTENTADOS=dFecEvaCre,
		ING_INFERIDOS=INGRESOS_DECLARADOS+ INGRESOS_OTROS-DEUDAS,
		FECHA_INFERIDOS=dFecEvaCre,
		INGRESOS_TOMA_DECISIONES=INGRESOS_DECLARADOS+ INGRESOS_OTROS-DEUDAS ,
		OTROS_INGRESOS_TOMA_DECISIONES =INGRESOS_OTROS,TIPOCREDITO
INTO #EVA_CONSUMO
 FROM #INGRE_INFE


--		SELECT * FROM #EVA_CONSUMO  WHERE cCodSolCre = '0120076822'


--DROP TABLE #EVA_CONSUMO
 
----============================EVALUACION EMPRESARIAL=====================================================

SELECT est,A.nNumEvaMes,cCodCliente,cCodSolCre,INGRESOS_DECLARADOS=B.nIngFueNeg+B.nImpOtrUef+B.nUtilidOpe,FECHA_DECLARADOS=a.dFecEvaCre,INGRESOS_SUSTENTADOS=B.nIngFueNeg+B.nImpOtrUef+B.nUtilidOpe,FECHA_SUSTENTADOS=dFecEvaCre, ING_INFERIDOS=b.nResultUef ,FECHA_INFERIDOS=dFecEvaCre,
 INGRESOS_TOMA_DECISIONES=B.nResultUef,OTROS_INGRESOS_TOMA_DECISIONES=B.nIngFueNeg+B.nImpOtrUef,TIPOCREDITO
 INTO #EVA_EMPRES
 FROM #TOTAL A
INNER JOIN KpydEpgEvaSol1 B
ON A.nNumEvaMes=B.nNumEvaMes

--SELECT * FROM #EVA_EMPRES  WHERE cCodSolCre = '0120076822'

DELETE B
FROM #EVA_EMPRES A
	INNER JOIN #EVA_CONSUMO B
		ON A.nNumEvaMes=B.nNumEvaMes

SELECT *
INTO #FINAL
 FROM #EVA_CONSUMO 
UNION 
SELECT * FROM #EVA_EMPRES

--SELECT * FROM #EVA_CONSUMO  WHERE cCodSolCre = '0020031289'
-- SELECT * FROM #EVA_EMPRES  WHERE cCodSolCre = '0020031289'




--SELECT * FROM #FINAL WHERE cCodSolCre = '0120076822'
 

--SELECT nResultUef,* FROM KpydEpgEvaSol1
--WHERE nNumEvaMes='963671'


 
 -----=======OTROS INGRESOS PARA CRÉDITOS HIPOTECARIOS CON EVALUACIÓN EMPRESARIAL=============================================
 
 --SELECT A.*,B.nIngFueNeg,B.nImpOtrUef,B.nUtilidOpe FROM #RVA_ING A
 --LEFT JOIN  KpydEpgEvaSol1 B
 --ON A.nNumEvaMes=B.nNumEvaMes
 
 



---======================GENERANDO DATOS PERSONALES======================================================

SELECT A.*,B.CCODSBS,B.cCodTipDocId,B.cNroDocIde,B.CNOMCLIENTE,B.cCodConyug
INTO #TOTAL_DAT_CLIENT
FROM  #FINAL  A
INNER JOIN CMACHYOCLI..CLIMCLIENTE B
ON A.cCodCliente=B.cCodCliente

--	SELECT * FROM #TOTAL_DAT_CLIENT  WHERE cCodSolCre = '0120076822'



SELECT A. *,NOMBRE_CONYUGE=B.cNomCliente,COD_SBS_CONYUGE=B.cCodSbs,TIPO_DOC_CONYUGE=B.cCodTipDocId  ,NUM_DOC_CONYUGE=B.cNroDocIde 
INTO #DATA
FROM #TOTAL_DAT_CLIENT A
	LEFT JOIN CMACHYOCLI..CLIMCLIENTE B
		ON A.cCodConyug=B.cCodCliente


--		SELECT * FROM #DATA WHERE cCodSolCre = '0120076822'


SELECT est,cCodSolCre,COD_SBS=CCODSBS,TIPO_DOC=cCodTipDocId,NUM_DOC=cNroDocIde,NOMBRE=CNOMCLIENTE,INGRESOS_DECLARADOS,FECHA_DECLARADOS,INGRESOS_SUSTENTADOS,FECHA_SUSTENTADOS,ING_INFERIDOS,
FECHA_INFERIDOS,OTROS_INGRESOS_TOMA_DECISIONES,COD_SBS_CONYUGE,TIPO_DOC_CONYUGE,NUM_DOC_CONYUGE ,INGRESOS_TOMA_DECISIONES,TIPOCREDITO
INTO #DATA_SUB_FINAL
FROM #DATA

-- SELECT * FROM #DATA_SUB_FINAL  WHERE cCodSolCre = '0120076822'

--drop table #ING_CONY

--SELECT* FROM #DATA_SUB_FINAL

--SELECT * FROM #DATA_SUB_FINAL



SELECT  est,A.cCodCliente,A.cCodSolCre,A.dFecEvaCre ,INGRESOS_DECLARADOS=ISNULL(SUM(B.nMonIngDeu),0),B.cCodRelCta
INTO #ING_CONY
FROM #TOTAL a
	LEFT JOIN  KpyDIngDeuInt b
		ON a.nNumEvaMes=b.nNumEvaMes
			AND cTipIngDeu='I' 
			AND B.cCodRelCta='C'
			--AND A.cCodSolCre='0020031289'
GROUP BY cCodCliente,A.cCodSolCre,A.dFecEvaCre ,B.cCodRelCta,est
 


SELECT A.*,INGRESOS_CONYUGE=ISNULL(B.INGRESOS_DECLARADOS,0) ,0  AS UTILIZACION_OTROS_INGRESOS , OTROS_INGRESOS = 'NA',CASE WHEN ISNULL(B.INGRESOS_DECLARADOS,0) > 0 THEN 1 ELSE 0 END AS UTILIZACION_INGRESOS_CONYUGE
INTO #CUR1
FROM #DATA_SUB_FINAL A
	LEFT JOIN #ING_CONY B
		ON A.cCodSolCre=B.cCodSolCre

SELECT * FROM #CUR1

-- SELECT * FROM #DATA_SUB_FINAL  WHERE cCodSolCre = '0120067033'

--	SELECT * FROM #CUR1 WHERE CCODSOLCRE = '0020091514'


--SELECT B.*
--FROM GENMCRECLI A
--INNER JOIN CMACHYOCLI..CLIMCLIENTES B
--	ON A.cCodCliente = B.CCODCLIENTE 
--WHERE A.CCODCTACRE = '107002101004801800 '


--SELECT CCODSOLCRE,CCODTIPCRE + CCODPRODUC + CCODSUBPRO ,* FROM  KPYMCRECONVEN WHERE CCODCTACRE = '107012101006090019'
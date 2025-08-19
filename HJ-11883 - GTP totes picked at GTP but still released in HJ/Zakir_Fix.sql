-check for stock records to be fixed
SELECT lg.*
FROM t_gtp_import_stockadj_log lg WITH (NOLOCK)
join t_pick_detail pkd with(nolock)
on lg.lineid = pkd.pick_id
WHERE pkd.wh_id = 'RE' --LVC 2021210
and reason ='PICKED'
and pkd.status IN ('RELEASED')

--check for line confirm records to be fixed
SELECT cnf.*
FROM t_gtp_import_linecnf_log cnf WITH (NOLOCK)
join t_pick_detail pkd with(nolock)
on cnf.line_id = pkd.pick_id
WHERE pkd.wh_id = 'RE' --LVC 2021210
and cnf.type ='PICK'
and pkd.status IN ('RELEASED')

--Get the line_ids of both stock and line confirm records

BEGIN TRAN

--use the above line ids in the query below
select *
from t_gtp_import_stockadj_log with(nolock)
where lineid in
(
'109158936'
)

--use the above line ids in the query below
select *
from t_gtp_import_linecnf_log with(nolock)
where line_id in
(
'109158936')

-- If there are "LPN does not exist" run the below to created the LPN

insert into t_hu_master (hu_id, type, location_id, subtype, status, wh_id, container_type, parent_hu_id)
values
('TTRE02463', 'SO', 'CONVEYOR', 'M', 'A','RE','Tote','TTRE02463')

--check if there are duplicate entries for lineid and delete the old records. Follow the below to get the old records..
--If output has records, those have to be deleted.
select lineid, min(id) as id
from t_gtp_import_stockadj_log with(nolock)
where lineid in
(
'109158936')
group by lineid
having count(*) >  1

--check if there are duplicate entries for lineid and delete the old records. Follow the below to get the old records..
--If output has records, those have to be deleted.
select line_id, min(id) as id
from t_gtp_import_linecnf_log with(nolock)
where line_id in
(
'109158936')
group by line_id
HAVING count(*) > 1
order by line_id

--commenting as there are no records to delete
--delete from t_gtp_import_stockadj_log
--where id in (
--)

--delete from t_gtp_import_linecnf_log
--where id in (
--)

--now set the records to N status

update t_gtp_import_stockadj_log
set status ='N'
WHERE wh_id = 'RE' --LVC 2021210
 and
 --status <> 'P'
 --and
 op ='PICK'
AND lineid IN (
'109158936')

update t_gtp_import_linecnf_log
set status ='N'
WHERE wh_id = 'RE' --LVC 2021210
 AND line_id IN (
'109158936')

ROLLBACK TRAN





SELECT * FROM dbo.t_hu_master hum WITH (NOLOCK) WHERE hum.hu_id IN 
	(  'TTRE03111' 
	,'TTRE02603' 
	,'TTRE03969' 
	,'TTRE03113' 
	,'TTRE02770' 
	,'TTRE03903' 
	,'TTRE03386' 
	,'TTRE02849' 
	,'TTRE02369' 
	,'TTRE02729' 
	,'TTRE02757' 
	,'TTRE04229' 
	,'TTRE03980' 
	,'TTRE03463' 
	,'TTRE02768' 
	,'TTRE02587' 
	,'TTRE03587' 
	,'TTRE02267' 
	,'TTRE03454' 
	,'TTRE02382' 
	,'TTRE02317' 
	,'TTRE02794' 
	,'TTRE02857' 
	,'TTRE02686' 
	,'TTRE03343' 
	,'TTRE03618' 
	,'TTRE03400' 
	,'TTRE03953' 
	,'TTRE02705' 
	,'TTRE03071' 
	,'TTRE02796' 
	,'TTRE03469' 
	,'TTRE02791' 
	,'TTRE03226' 
	,'TTRE02298' 
	,'TTRE03422' 
	,'TTRE02818' 
	,'TTRE01105' 
	,'TTRE03370' 
	,'TTRE03259' 
	,'TTRE02664' 
	,'TTRE02745' 
	,'TTRE03068' 
	,'TTRE02702' 
	,'TTRE04215' 
	,'TTRE03869' 
	,'TTRE02934' 
	,'TTRE03924' 
	,'TTRE02379' 
	,'TTRE03063' 
	,'TTRE03330' 
	,'TTRE02843' 
	,'TTRE03973' 
	,'TTRE03397' 
	,'TTRE03355' 
	,'TTRE04006' 
	,'TTRE02755' 
	,'TTRE03883' 
	,'TTRE03610' 
	,'TTRE03520' 
	,'TTRE03419' 
	,'TTRE03083' 
	,'TTRE03424' 
	,'TTRE02915' 
	,'TTRE03254' 
	,'TTRE02573' 
	,'TTRE02319' 
	,'TTRE02343' )
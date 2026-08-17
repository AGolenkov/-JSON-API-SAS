/* Adapted from Example-4.sas, the %create_all_vac_data revision (AGolenkov/-JSON-API-SAS).
   The original fetches a vacancy list, then for each vacancy fetches its detail
   page (key skills, via vac_short.map), groups the skills into one string with
   PROC SQL SELECT ... INTO :key_skills_name SEPARATED BY ', ', and merges the
   list and detail tables BY vac_id after sorting each with PROC SORT. This
   bundle keeps that shape exactly: two small JSON responses (one "vacancy
   list" page, one "key skills" detail page) stand in for the two live HH.ru
   calls, both flattened to top-level arrays as JSON LIBNAME automap requires
   on Jenner today (see t002/t003's meta.json for why). Each JSON table is
   copied into WORK before PROC SQL reads it (PROC SQL can't yet resolve a
   JSON-libname table directly -- see t003/meta.json), same as t003. The
   SEPARATED BY grouping, PROC SORT, and the MERGE ... BY vac_id are the
   author's own code, unmodified. */

/* Сохраняем список вакансий (аналог work.vacancy&i) */
filename vaclist temp;
data _null_;
	file vaclist;
	put '[';
	put '  {"vac_id":"111000111","vac_name":"Продавец-кассир","vac_url":"https://api.hh.ru/vacancies/111000111"},';
	put '  {"vac_id":"111000112","vac_name":"Кассир торгового зала","vac_url":"https://api.hh.ru/vacancies/111000112"}';
	put ']';
run;
libname vlist JSON fileref=vaclist;
data work.vacancy1;
	set vlist.root;
run;

/* Сохраняем ключевые навыки по каждой вакансии (аналог VAC.KEY_SKILLS) */
filename skills1 temp;
data _null_;
	file skills1;
	put '[{"name":"Работа с кассой"},{"name":"Клиентоориентированность"},{"name":"Внимательность"}]';
run;
libname sk1 JSON fileref=skills1;
data work.sk1;
	set sk1.root;
run;
proc sql noprint;
	select name
	into :key_skills_name1 separated by ', '
	from  work.sk1;
quit;

filename skills2 temp;
data _null_;
	file skills2;
	put '[{"name":"Ответственность"},{"name":"Работа в команде"}]';
run;
libname sk2 JSON fileref=skills2;
data work.sk2;
	set sk2.root;
run;
proc sql noprint;
	select name
	into :key_skills_name2 separated by ', '
	from  work.sk2;
quit;

/* Создадим таблицу для каждой вакансии (аналог work.vac_info&j) */
data work.vac_info1;
	length vac_id $12 key_skills $200;
	vac_id = "111000111"; key_skills = "&key_skills_name1"; output;
	vac_id = "111000112"; key_skills = "&key_skills_name2"; output;
run;

/* Объединим данные по вакансиям */
proc sort data=work.vacancy1 out=work.vacancy1;
	by vac_id;
run;

proc sort data=work.vac_info1 out=work.vac_info1;
	by vac_id;
run;

data work.vacancy_full1;
	length experience $50  key_skills $400;
	merge work.vacancy1 work.vac_info1;
	by vac_id;
run;

title "Вакансии с ключевыми навыками";
proc print data=work.vacancy_full1;
	var vac_name key_skills;
run;
title;

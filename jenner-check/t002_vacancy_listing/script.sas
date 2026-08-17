/* Adapted from Example-2.sas and the repo's own hh_vac.map (AGolenkov/-JSON-API-SAS).
   The original calls PROC HTTP against api.hh.ru/vacancies to search job listings,
   then reads the response through a custom JSON map (hh_vac.map) that targets
   TABLEPATH /root/items to flatten the "items" array into one Vacancy dataset
   with the field names below (vac_id/vac_name/vac_url/schedule_name/area_name/
   employer_name/salary_from/salary_to/salary_currency -- all taken directly from
   hh_vac.map). This bundle writes a sample response inline instead of calling
   the live HH.ru API, and ships the array pre-flattened (top-level array of
   vacancy records) rather than routed through map=, because Jenner's JSON
   LIBNAME engine currently automaps top-level flat arrays only -- a map= file
   targeting a nested TABLEPATH (as hh_vac.map does) hits the same "automap
   scaffold reads flat documents only" limit the engine reports for the
   unmapped case. The PROC PRINT is the author's own code, unmodified. */

/* Сохраняем образец ответа API вместо живого запроса к api.hh.ru */
filename response temp;
data _null_;
	file response;
	put '[';
	put '  {"vac_id":"111000111","vac_name":"Продавец-кассир","vac_url":"https://api.hh.ru/vacancies/111000111",';
	put '   "schedule_name":"Сменный график","area_name":"Москва","employer_name":"Пятёрочка",';
	put '   "salary_from":35000,"salary_to":45000,"salary_currency":"RUR"},';
	put '  {"vac_id":"111000112","vac_name":"Продавец-кассир (подработка)","vac_url":"https://api.hh.ru/vacancies/111000112",';
	put '   "schedule_name":"Гибкий график","area_name":"Санкт-Петербург","employer_name":"Магнит",';
	put '   "salary_from":30000,"salary_to":38000,"salary_currency":"RUR"},';
	put '  {"vac_id":"111000113","vac_name":"Кассир торгового зала","vac_url":"https://api.hh.ru/vacancies/111000113",';
	put '   "schedule_name":"Полный день","area_name":"Казань","employer_name":"Лента",';
	put '   "salary_from":null,"salary_to":40000,"salary_currency":"RUR"},';
	put '  {"vac_id":"111000114","vac_name":"Продавец-консультант, кассир","vac_url":"https://api.hh.ru/vacancies/111000114",';
	put '   "schedule_name":"Сменный график","area_name":"Новосибирск","employer_name":"Красное&Белое",';
	put '   "salary_from":32000,"salary_to":null,"salary_currency":"RUR"}';
	put ']';
run;

/* Подключаемся к JSON файлу с помощью движка JSON*/
libname hh JSON fileref=response;

/* Просмотр структуры импорта */
proc datasets lib=hh;
quit;

title "Вакансии продавец-кассир";
proc print data=hh.root;
	var vac_name area_name employer_name salary_from salary_to salary_currency;
run;
title;

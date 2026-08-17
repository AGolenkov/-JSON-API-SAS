/* Adapted from Example-1.sas (AGolenkov/-JSON-API-SAS).
   The original calls PROC HTTP against api.open-notify.org/astros.json; this
   bundle writes a sample response inline instead so the whole thing runs
   standalone from one script (see meta.json for what changed). The JSON shape
   is flattened to a top-level array of records (name/craft) -- Jenner's JSON
   LIBNAME engine currently automaps top-level flat arrays, not objects that
   wrap the array under a key (the original {"people": [...]} shape). Everything
   after the read -- the JSON libname assignment and the PROC PRINT with its
   "Кто сейчас в космосе?" title -- is the author's own code, unmodified. */

/* Сохраняем образец ответа API вместо живого запроса к api.open-notify.org */
filename response temp;
data _null_;
	file response;
	put '[';
	put '  {"name": "Oleg Kononenko", "craft": "ISS"},';
	put '  {"name": "Nikolai Chub", "craft": "ISS"},';
	put '  {"name": "Tracy Caldwell Dyson", "craft": "ISS"},';
	put '  {"name": "Matthew Dominick", "craft": "ISS"},';
	put '  {"name": "Michael Barratt", "craft": "ISS"},';
	put '  {"name": "Jeanette Epps", "craft": "ISS"},';
	put '  {"name": "Alexander Grebenkin", "craft": "ISS"},';
	put '  {"name": "Li Guangsu", "craft": "Tiangong"},';
	put '  {"name": "Li Cong", "craft": "Tiangong"},';
	put '  {"name": "Ye Guangfu", "craft": "Tiangong"}';
	put ']';
run;

/* Подключаемся к JSON файлу с помощью движка JSON*/
libname astro JSON fileref=response;

/* Отображаем результат в виде распечатки */
title "Кто сейчас в космосе? Дата: &sysdate9";

proc print data=astro.root;
	var  name craft;
run;

title;

/* Adapted from Example-3.sas / %create_all_vac_data (AGolenkov/-JSON-API-SAS)
   and the repo's own num_pages.map. The original calls PROC HTTP against
   api.hh.ru/vacancies, then reads the "pages" field of the response through
   num_pages.map (a flat single-object map: TABLEPATH "/root", one NUMERIC
   variable "pages") and pulls it into a macro variable with
   PROC SQL ... SELECT pages-1 INTO :num_pages -- exactly the pattern the
   macro then loops over with %DO i=0 %TO &num_pages. This bundle writes a
   sample response inline instead of calling the live HH.ru API; num_pages.map
   is reproduced verbatim (its JSON shape needs no reshaping -- a flat object,
   no array, is the one case in the repo Jenner's JSON engine reads natively).
   One hop is added before the SELECT: a DATA step copies the mapped JSON
   table into a WORK dataset before PROC SQL reads it, because PROC SQL can't
   yet resolve a JSON-libname table directly on Jenner. The SELECT ... INTO,
   the %cmpres cleanup, and the pages-1 arithmetic are the author's own code,
   unmodified. */

/* Сохраняем образец ответа API вместо живого запроса к api.hh.ru */
filename response temp;
data _null_;
	file response;
	put '{"pages": 4, "per_page": 50, "found": 187}';
run;

/* Создаем файл для хранения пользовательской карты JSON (как в num_pages.map) */
filename num_p temp;
data _null_;
	file num_p;
	put '{';
	put '  "DATASETS": [';
	put '    {  "DSNAME": "Num_pages",';
	put '       "TABLEPATH": "/root",';
	put '       "VARIABLES": [';
	put '        {';
	put '          "NAME": "pages",';
	put '          "TYPE": "NUMERIC",';
	put '          "PATH": "/root/pages"';
	put '        }';
	put '      ]';
	put '	}';
	put '  ]';
	put '}';
run;

libname hh_p_num JSON fileref=response map=num_p;

/* копируем в WORK, чтобы PROC SQL мог прочитать таблицу (см. meta.json) */
data work.num_pages;
	set hh_p_num.num_pages;
run;

/* поместим число страниц в макро переменную */
proc sql noprint;
	select pages-1
	into :num_pages
	from  work.num_pages;
quit;

/* Уберем лишние начальные пробелы */
%let num_pages = %cmpres(&num_pages);

%put NOTE: num_pages resolved to &num_pages (0-indexed last page, from a 4-page response);

data _null_;
	length msg $60;
	msg = cats("Pages to fetch: 0..", &num_pages);
	put msg;
run;

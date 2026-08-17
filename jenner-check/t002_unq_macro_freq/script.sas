/* Bundle t002_unq_macro_freq
   Source: utl-frequencies-and-distinct-counts-by-one-or-two-dimension-variables.sas
   (the %unq macro, lines ~223-250 of the upstream script).

   %unq is defined upstream as a SAS windowing "command macro"
   (/cmd parmbuff), driven by &syspbuff -- the interactive command-line
   parameter buffer that's only populated when the macro is typed as a
   command in an interactive SAS session (e.g. "unq trt race" on the
   command line). That invocation style has no meaning in a headless
   batch/API run, so &syspbuff is always empty outside windowing SAS.

   This bundle keeps the macro's real body -- the DOSUBL'd PROC SQL that
   reports count(distinct(usubjid)) and count(*) grouped by the requested
   variable(s), titled the same way -- and swaps /cmd parmbuff + &syspbuff
   for ordinary positional macro parameters so it can be called directly.
   Same SQL, same GROUP BY logic, same title text; only the parameter-
   passing mechanism changed. */

data pain_study;
  length trt $16 race $24;
  set sashelp.cars(rename=(make=race drivetrain=trt) keep=make drivetrain where=(race=:"C"));
  usubjid = int(31*uniform(1234));
  select (race);
    when ('Cadillac ') race='OTHER';
    when ('Chevrolet') race='MARTIAN';
    when ('Chrysler ') race='VENUSIAN';
  end;
  select (trt);
    when ('All')   trt='IBUPROEN';
    when ('Front') trt='ASPIRIN';
    when ('Rear')  trt='Placebo';
  end;
  pain_level=int(11*uniform(2345));
run;

%macro unq_call(dsn, arg);
   %let rc=%sysfunc(dosubl('
     title "Dataset=&dsn  frequecies and distinct count for &arg";
     proc sql;
        select
           &arg
          ,count(distinct(usubjid)) as UNIQUE_USUBJID
          ,count(*)                 as OBSEVATIONS
        from
          &dsn
        group
          by &arg
     ;quit;
     '));
%mend unq_call;

%unq_call(pain_study, trt)
%unq_call(pain_study, race)

/* Bundle t001_pain_study_datastep
   Source: utl-frequencies-and-distinct-counts-by-one-or-two-dimension-variables.sas
   (the "pain_study" DATA step that seeds the demo used throughout the post,
   lines ~51-66 of the upstream script). Copied verbatim: it already builds
   its own input from sashelp.cars, so no substitution was required. */

data pain_study ;
  length trt $16 race $24;
  set sashelp.cars(rename=(make=race drivetrain=trt)  keep= make drivetrain where=(race=:"C"));
  usubjid = int(31*uniform(1234));
  select (race);
    when ('Cadillac '  ) race='OTHER';
    when ('Chevrolet'  ) race='MARTIAN';
    when ('Chrysler '  ) race='VENUSIAN';
  end; /* no need for otherwise */
  select (trt);
    when ('All'  ) trt='IBUPROEN';
    when ('Front') trt='ASPIRIN';
    when ('Rear' ) trt='Placebo';
  end;
  pain_level=int(11*uniform(2345));
run;quit;

title "Dataset=pain_study  frequencies and distinct count for trt race (hardcoded for usubjid)";
proc sql;
   select
      trt
     ,race
     ,count(distinct(usubjid)) as UNIQUE_USUBJID
     ,count(*)                 as OBSEVATIONS
   from
     pain_study
   group
     by trt, race
   ;
quit;

proc print data=pain_study(obs=10) noobs;
run;

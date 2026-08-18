/* Adapted from "Table S6.sas" (sensitivity analysis: dichotomize the single
   chemical by 80th percentile, then run logistic regression). Original pulls
   from LIBNAME ep 'C:\nus_project\...\chemical_diet_final_analysis' (a
   private birth-cohort exposure dataset). Here that LIBNAME is replaced with
   30 fabricated participants (sequential SYN### ids, no real values)
   carrying one log-transformed chemical biomarker, a diet-quality score, and
   the grouped covariates the CLASS statement expects. The %quint macro
   (PROC UNIVARIATE percentile output + CALL SYMPUT to derive an 80th
   percentile cutpoint, then a DATA step dichotomizing the variable) and the
   %RunReg macro (PROC LOGISTIC with CLASS .../param=reference ref=first and
   the covb/INFLUENCE options) are byte-identical to the original; only the
   call list is trimmed from ~50 chemicals down to 1 representative one. */

data chemical_diet_final_analysis;
  input subject_id $ log_BetaHCH aMed_noalc energy momage PA_Tot_v0
        momrace momBMI_group momedu income_groupnew parity Cotinine_group;
  datalines;
SYN001 -1.002 4.6 1846 26 2.5 1 2 2 3 1 1
SYN002 -1.610 6.3 1602 28 0.1 2 1 1 3 3 1
SYN003 -2.171 3.6 2164 28 1.6 1 1 1 1 0 1
SYN004 -1.257 7.5 2151 22 0.3 3 3 1 3 2 1
SYN005 -2.763 5.3 1681 37 2.9 2 2 3 3 0 2
SYN006 -0.658 3.3 2013 38 2.8 3 1 1 3 3 2
SYN007 -1.155 6.8 1993 20 2.8 1 1 2 3 0 2
SYN008 -1.100 5.2 1862 36 2.7 3 2 1 3 3 1
SYN009 -2.631 5.7 1617 35 2.7 2 3 1 1 3 1
SYN010 -1.098 6.8 1627 20 0.7 3 2 1 2 3 1
SYN011 -0.791 3.7 1867 26 2.3 1 1 1 1 0 1
SYN012 -0.604 4.2 2113 32 2.9 3 3 3 3 3 2
SYN013 -1.734 6.0 1705 35 1.9 2 3 2 2 3 1
SYN014 -2.954 5.4 1636 20 2.2 1 1 3 1 1 1
SYN015 -1.052 3.8 1993 29 1.4 2 3 3 2 1 2
SYN016 -0.886 4.4 1688 36 1.0 1 2 2 3 3 2
SYN017 -1.739 5.0 1861 32 2.9 3 3 3 2 0 2
SYN018 -1.312 3.7 1968 21 0.6 3 3 3 3 0 1
SYN019 -0.860 7.8 1722 40 2.1 1 2 1 3 2 1
SYN020 -1.305 6.7 2196 32 0.3 3 2 1 2 3 1
SYN021 -2.882 6.7 1752 35 1.2 3 1 2 1 0 1
SYN022 -2.060 3.6 1867 39 2.8 3 1 3 3 0 1
SYN023 -2.887 8.0 1997 36 2.1 1 3 2 1 2 2
SYN024 -1.828 3.9 2191 33 2.8 2 3 3 3 1 2
SYN025 -1.259 4.1 1914 40 2.0 2 3 2 1 2 1
SYN026 -2.364 7.0 1761 31 2.0 2 3 2 2 2 2
SYN027 -2.402 7.7 2091 38 2.0 2 2 1 1 2 2
SYN028 -1.920 5.6 2032 32 2.6 1 3 2 3 2 2
SYN029 -1.775 4.9 1773 32 1.2 3 2 3 2 0 2
SYN030 -0.633 5.2 2052 38 0.1 1 2 2 2 2 1
;
run;

%macro quint(indata,var,quintvar);
proc univariate noprint data=&indata;
var &var;
output out=quintile pctlpts=20 40 60 80 pctlpre=pct; run;
data _null_;
set quintile;
call symput('p1',pct20) ;
call symput('p2',pct40) ;
call symput('p3',pct60) ;
call symput('p4',pct80) ;
run;

data &indata;
set &indata;
if &var =. then    &quintvar = .;
else if &var le &p1 then &quintvar=0;
else if &var le &p2 then &quintvar=0;
else if &var le &p3 then &quintvar=0;
else if &var le &p4 then &quintvar=0;
else &quintvar=1;
run;
%mend quint;

%quint(chemical_diet_final_analysis,log_BetaHCH,log_BetaHCH_g);

data chemical_diet_80th;
set chemical_diet_final_analysis;
run;

%macro RunReg(y,x);
PROC logistic desc data=chemical_diet_80th;
ods output OddsRatios=TEI&y;
class momrace momBMI_group momedu income_groupnew parity Cotinine_group/param=reference ref=first;
model &y=&x energy momage	PA_Tot_v0 momrace momBMI_group momedu income_groupnew parity	Cotinine_group/covb INFLUENCE;
run;
%mend;

%RunReg(log_BetaHCH_g,aMed_noalc);

data TEI;
 set TEI:;
run;

proc print data=TEI;
run;

proc datasets library=work nolist nodetails kill;
run; quit;

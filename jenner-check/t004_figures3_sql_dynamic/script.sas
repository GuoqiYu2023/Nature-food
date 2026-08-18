/* Adapted from "creat source results for Figure S3.sas" (associations of
   each constituent food group with each chemical). Original pulls from
   LIBNAME ep 'C:\nus_project\...\chemical_diet_final_analysis' (a private
   birth-cohort exposure dataset). Here that LIBNAME is replaced with 20
   fabricated participants (sequential SYN### ids, no real values) carrying
   two diet food-group scores and two log-transformed chemical biomarkers.
   The array/vname() cross-join into a long "allvar" table, the
   PROC SQL create table ... select distinct *, monotonic(), the %RunReg
   macro invoked once per (x,y) pair via CALL EXECUTE from a data _null_
   step, and the final concatenation are byte-identical in structure to the
   original; only the food-group and chemical panels are trimmed from ~90x90
   combinations down to 2x2=4. */

data chemical_diet_final_analysis;
  input subject_id $ DASH_fruit_s AHEI_vegetable_s log_BetaHCH log_HCB
        energy momage PA_Tot_v0 TotalLipid
        momrace1 momrace2 momrace3 momBMI_group1 momBMI_group2 momedu1 momedu2
        income_groupnew1 income_groupnew2 income_groupnew3 parity
        Cotinine_group1 Cotinine_group2;
  datalines;
SYN001 -1.46 -1.16 -2.11 -1.52 1742 23 1.6 327.9 1 0 0 1 0 1 0 0 0 1 0 1 0
SYN002 -0.81 0.70 -1.97 -2.00 1695 23 0.1 385.0 0 1 0 0 1 1 0 1 0 0 2 0 1
SYN003 -0.41 1.37 -2.29 -1.98 2198 37 0.2 162.9 1 0 0 0 1 1 0 1 0 0 1 0 1
SYN004 -1.41 0.71 -1.63 -1.55 1823 26 2.4 332.5 1 0 0 0 1 1 0 0 1 0 0 0 1
SYN005 -0.49 -0.50 -2.10 -1.55 1923 26 2.9 398.4 0 1 0 1 0 0 1 1 0 0 1 1 0
SYN006 -1.41 0.88 -2.13 -1.24 2008 29 2.7 312.3 1 0 0 1 0 0 1 1 0 0 2 0 1
SYN007 -0.29 -1.35 -1.79 -1.93 1722 26 0.6 190.6 1 0 0 0 1 1 0 0 1 0 2 0 1
SYN008 1.44 -0.03 -1.91 -1.35 2097 24 2.4 301.6 0 1 0 1 0 0 1 0 1 0 3 0 1
SYN009 -0.79 -1.21 -1.92 -1.75 1646 24 0.4 366.3 1 0 0 1 0 1 0 0 1 0 1 0 1
SYN010 0.18 0.04 -1.79 -1.70 1832 36 0.6 303.6 0 1 0 0 1 0 1 1 0 0 2 1 0
SYN011 0.07 -0.46 -2.31 -1.91 1988 38 2.3 160.5 0 0 1 1 0 0 1 1 0 0 1 1 0
SYN012 -0.36 -0.58 -2.07 -1.49 2154 38 0.7 344.7 0 0 1 1 0 1 0 0 1 0 2 0 1
SYN013 0.11 -0.20 -1.80 -1.99 1634 34 1.2 199.6 1 0 0 0 1 0 1 0 1 0 2 1 0
SYN014 0.81 -1.30 -2.25 -1.58 2091 35 1.4 313.0 0 0 1 1 0 0 1 1 0 0 0 0 1
SYN015 -1.04 0.92 -1.67 -1.22 1883 32 0.8 221.1 1 0 0 0 1 0 1 1 0 0 1 1 0
SYN016 1.04 0.12 -2.18 -2.10 2187 26 0.1 376.6 0 1 0 0 1 0 1 0 0 1 2 0 1
SYN017 0.87 -0.31 -2.29 -1.31 2020 21 2.5 210.6 0 0 1 1 0 1 0 0 1 0 2 0 1
SYN018 1.45 0.89 -2.44 -1.95 2103 33 0.4 161.9 0 1 0 1 0 0 1 1 0 0 3 1 0
SYN019 -1.27 -0.02 -2.03 -1.93 2089 20 2.7 356.8 0 0 1 0 1 1 0 1 0 0 0 0 1
SYN020 1.08 -1.33 -1.93 -1.29 1929 39 1.2 254.5 1 0 0 0 1 1 0 0 0 1 3 0 1
;
run;

data allvar;
 set chemical_diet_final_analysis;
 array xvar[*] DASH_fruit_s AHEI_vegetable_s;
 array yvar[*] log_BetaHCH log_HCB;
 do i=1 to dim(xvar);
  do j=1 to dim(yvar);
  xv=vname(xvar[i]);
  yv=vname(yvar[j]);
  output;
 end;
 end;
 keep xv yv;
run;

proc sort data=allvar nodupkey;
 by xv yv;
run;

proc sql;
 create table varlist as
 select distinct *, monotonic() as obs
 from allvar;
quit;

%macro RunReg(obs,y,x);
ods output close;
proc reg DATA=chemical_diet_final_analysis;
ods output ParameterEstimates=adjusted&obs;
model &y=&x energy momage	PA_Tot_v0 momrace1 momrace2 momrace3 momBMI_group1 momBMI_group2 momedu1 momedu2 income_groupnew1 income_groupnew2 income_groupnew3 parity	Cotinine_group1 Cotinine_group2/TOL VIF COLLIN DW INFLUENCE;
quit;
data adjusted&obs;
 set adjusted&obs;
 length x y $200;
 x="&x";
 y="&y";
run;
%mend;

data _null_;
 set varlist;
 call execute('%nrstr(%RunReg('||strip(obs)||','||strip(yv)||','||strip(xv)||'))');
run;

data final;
 set adjusted:;
run;

proc print data=final;
run;

proc datasets library=work nolist nodetails kill;
run; quit;

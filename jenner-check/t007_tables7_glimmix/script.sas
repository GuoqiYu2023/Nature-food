/* Adapted from "Table S7.sas" (sensitivity analysis with geographical region
   / study site included as a random intercept). Original pulls from
   LIBNAME ep 'C:\nus_project\...\chemical_diet_final_analysis' (a private
   birth-cohort exposure dataset). Here that LIBNAME is replaced with 30
   fabricated participants (sequential SYN### ids, no real values) spread
   across 3 fake study sites, carrying one log-transformed chemical
   biomarker, a diet-quality score, and the grouped covariates the CLASS
   statement expects. The %RunReg macro, its CLASS statement, its PROC
   GLIMMIX model statement (solution ddfm=kr), the RANDOM intercept /
   subject=SITE_ID_fm002 type=un statement, and the ODS OUTPUT
   ParameterEstimates capture are byte-identical to the original; only the
   call list is trimmed from ~50 chemicals down to 1 representative one. */

data chemical_diet_final_analysis;
  input subject_id $ SITE_ID_fm002 log_BetaHCH aMed_noalc energy momage PA_Tot_v0
        momrace momBMI_group momedu income_groupnew parity Cotinine_group;
  datalines;
SYN001 1 -2.41 5.0 1603 36 0.3 3 1 2 1 3 1
SYN002 2 -2.48 6.3 2091 22 1.6 1 3 3 3 1 1
SYN003 3 -2.36 5.5 1735 29 1.2 2 3 1 2 2 1
SYN004 1 -2.43 4.4 2035 34 2.3 3 1 3 2 0 1
SYN005 2 -1.67 4.5 2135 30 1.0 2 3 1 2 1 2
SYN006 3 -2.26 4.3 2118 29 0.6 1 1 2 1 3 1
SYN007 1 -2.02 5.2 1705 36 1.1 3 1 3 3 2 2
SYN008 2 -1.93 4.4 1805 34 0.1 3 1 3 1 0 2
SYN009 3 -2.07 4.3 2018 24 0.7 2 3 1 2 3 1
SYN010 1 -2.09 3.3 1692 24 2.1 1 3 3 2 0 2
SYN011 2 -1.99 6.7 2077 35 1.4 2 1 3 3 3 2
SYN012 3 -1.52 7.6 1972 22 1.3 2 3 1 1 3 2
SYN013 1 -1.71 3.2 2198 21 2.1 1 1 2 3 0 1
SYN014 2 -1.61 5.9 1745 20 0.7 3 1 2 1 0 2
SYN015 3 -2.07 5.5 1605 20 2.3 3 1 2 3 1 1
SYN016 1 -1.59 5.3 2181 32 2.5 2 1 3 3 3 2
SYN017 2 -2.42 5.2 2188 31 1.1 2 3 3 2 2 2
SYN018 3 -2.46 3.7 1784 39 1.1 2 2 1 3 3 2
SYN019 1 -2.34 5.4 1744 38 1.9 3 1 2 3 0 1
SYN020 2 -2.10 7.9 1873 20 0.5 1 2 3 1 1 1
SYN021 3 -2.26 5.4 2118 29 0.7 1 3 3 3 1 2
SYN022 1 -2.23 7.6 1614 33 2.9 3 3 2 3 1 1
SYN023 2 -1.79 5.4 2173 33 2.5 3 2 3 2 3 2
SYN024 3 -1.95 3.4 2164 39 0.9 2 2 1 1 3 1
SYN025 1 -1.85 7.1 1757 23 2.1 3 3 3 2 2 1
SYN026 2 -1.54 5.9 1813 28 0.7 1 3 1 1 3 2
SYN027 3 -2.30 6.4 1673 23 0.2 2 2 1 1 3 2
SYN028 1 -1.97 6.0 2000 31 0.5 2 2 1 3 2 1
SYN029 2 -1.60 6.2 1905 23 2.0 2 2 1 2 0 2
SYN030 3 -2.26 3.8 2168 21 1.6 2 1 2 2 0 1
;
run;

%macro RunReg(y, x);
  PROC GLIMMIX data=chemical_diet_final_analysis;
    class SITE_ID_fm002 momrace	momBMI_group	momedu	income_groupnew	Cotinine_group;
    model &y = &x energy momage	PA_Tot_v0 momrace	momBMI_group	momedu	income_groupnew	parity Cotinine_group/ solution ddfm=kr;
    random intercept / subject=SITE_ID_fm002 type=un;
    ods output ParameterEstimates=adjust_TEI&y;
  run;
%mend;

%RunReg(log_BetaHCH,aMed_noalc);

data adjust_TEI;
 set adjust_TEI:;
run;

proc print data=adjust_TEI;
run;

proc datasets library=work nolist nodetails kill;
run; quit;

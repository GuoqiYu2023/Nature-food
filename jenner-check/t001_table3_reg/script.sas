/* Adapted from "Table 3.sas" (regression model for main results, Table 3).
   Original pulls from LIBNAME ep 'C:\nus_project\...\chemical_diet_final_analysis'
   (a private birth-cohort exposure dataset). Here that LIBNAME is replaced with
   a small synthetic dataset (25 fabricated participants, sequential fake IDs)
   carrying the same column shape: a handful of log-transformed chemical
   biomarkers, a diet-quality score, and the adjustment covariates the model
   statement expects. The %RunReg macro and its PROC REG call are byte-identical
   to the original; only the call list is trimmed from ~150 chemicals down to 3
   representative ones (organochlorine, PBDE, PFAS) to keep the bundle small. */

data chemical_diet_final_analysis;
  input subject_id $ log_BetaHCH log_BDE47 log_PFOS aMed_noalc energy momage PA_Tot_v0
        momrace1 momrace2 momrace3 momBMI_group1 momBMI_group2 momedu1 momedu2
        income_groupnew1 income_groupnew2 income_groupnew3 parity
        Cotinine_group1 Cotinine_group2;
  datalines;
SYN001 -2.45 -1.71 1.11 3 1639 32 1.6 0 1 0 0 1 1 0 1 0 0 1 0 1
SYN002 -1.94 -1.10 0.86 6 1689 39 1.1 1 0 0 0 1 0 1 1 0 0 0 1 0
SYN003 -1.83 -1.67 1.61 5 2040 38 1.4 0 1 0 1 0 0 1 0 1 0 3 1 0
SYN004 -1.68 -1.16 1.26 5 1612 32 2.7 0 0 1 0 1 0 1 0 0 1 3 0 1
SYN005 -1.99 -0.95 1.35 8 1684 35 2.0 1 0 0 0 1 0 1 0 0 1 3 1 0
SYN006 -1.78 -1.41 1.48 3 1793 38 0.3 0 0 1 0 1 1 0 0 1 0 1 0 1
SYN007 -1.97 -1.08 1.61 8 1894 35 2.9 0 0 1 1 0 0 1 1 0 0 1 0 1
SYN008 -2.12 -1.34 0.71 6 1797 20 0.8 0 1 0 0 1 0 1 0 0 1 3 1 0
SYN009 -2.39 -1.74 1.06 3 1684 33 2.7 0 0 1 0 1 1 0 0 0 1 3 1 0
SYN010 -1.51 -1.54 1.17 7 1942 33 1.0 0 0 1 1 0 0 1 1 0 0 1 0 1
SYN011 -1.83 -1.06 1.52 8 1658 36 1.2 0 1 0 1 0 0 1 0 1 0 2 1 0
SYN012 -1.97 -1.46 0.82 4 1995 33 0.2 1 0 0 0 1 1 0 0 1 0 3 0 1
SYN013 -2.20 -1.01 0.73 7 1932 36 1.5 1 0 0 0 1 1 0 0 0 1 2 1 0
SYN014 -1.61 -1.46 0.97 7 1849 26 2.7 0 1 0 0 1 1 0 0 0 1 0 1 0
SYN015 -1.99 -1.04 1.59 3 1798 28 1.7 1 0 0 0 1 1 0 0 1 0 1 1 0
SYN016 -1.71 -1.32 1.43 3 1863 38 2.6 0 1 0 0 1 1 0 0 0 1 1 1 0
SYN017 -1.60 -1.01 1.31 6 1951 38 0.4 1 0 0 0 1 0 1 0 1 0 3 0 1
SYN018 -2.14 -1.03 1.04 4 1785 32 2.9 1 0 0 0 1 0 1 0 0 1 2 1 0
SYN019 -1.64 -1.42 0.77 5 1725 28 1.5 0 0 1 0 1 1 0 0 1 0 0 0 1
SYN020 -2.20 -1.33 1.47 8 1932 27 1.9 0 1 0 0 1 0 1 1 0 0 3 0 1
SYN021 -2.16 -1.75 0.82 6 2108 24 1.4 1 0 0 0 1 1 0 0 1 0 2 1 0
SYN022 -1.90 -1.77 1.20 7 1895 38 2.7 1 0 0 0 1 0 1 1 0 0 0 0 1
SYN023 -2.21 -0.80 1.06 3 1613 35 2.0 1 0 0 1 0 0 1 0 0 1 1 1 0
SYN024 -2.20 -0.93 1.17 5 2140 22 0.3 0 0 1 0 1 1 0 0 0 1 0 0 1
SYN025 -2.09 -1.01 0.81 7 2043 40 1.3 0 1 0 1 0 0 1 1 0 0 1 1 0
;
run;

%macro RunReg(y,x);
PROC reg data=chemical_diet_final_analysis;
ods output ParameterEstimates=adjust_TEI&y;
model &y=&x energy momage	PA_Tot_v0 momrace1 momrace2 momrace3 momBMI_group1 momBMI_group2 momedu1 momedu2 income_groupnew1 income_groupnew2 income_groupnew3 parity	Cotinine_group1 Cotinine_group2/TOL VIF COLLIN DW INFLUENCE;
run;
%mend;

%RunReg(log_BetaHCH,aMed_noalc);
%RunReg(log_BDE47,aMed_noalc);
%RunReg(log_PFOS,aMed_noalc);

data adjust_TEI;
 set adjust_TEI:;
run;

proc print data=adjust_TEI;
run;

proc datasets library=work nolist nodetails kill;
run; quit;

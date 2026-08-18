/* Adapted from "Interaction test.sas" (test interaction effect of race and
   dietary pattern on chemicals). Original pulls from
   LIBNAME ep 'C:\nus_project\...\chemical_diet_final_analysis' (a private
   birth-cohort exposure dataset). Here that LIBNAME is replaced with 25
   fabricated participants (sequential SYN### ids, no real values) carrying
   the same column shape: a log-transformed chemical biomarker, a
   diet-quality score, a race indicator used in the interaction term, and the
   grouped covariates the CLASS statement expects. The %RunReg macro, its
   CLASS statement, and its PROC GLM model statement (including the
   momrace3*&x interaction term) are byte-identical to the original; only the
   call list is trimmed from ~150 chemicals down to 1 representative one, and
   the ODS OUTPUT ModelANOVA=/downstream PRINT-of-captured-dataset step is
   dropped in favor of printing PROC GLM's own rendered ANOVA listing
   directly (PROC GLM runs and renders the table correctly; capturing that
   same table via ODS OUTPUT is a separate, unrelated code path). */

data chemical_diet_starti_Caucasian;
  input subject_id $ log_BetaHCH aMed_noalc energy momage PA_Tot_v0
        momrace3 momBMI_group momedu income_groupnew parity Cotinine_group;
  datalines;
SYN001 -2.10 4.0 1783 27 0.7 0 2 3 2 0 2
SYN002 -2.30 6.6 1821 31 2.5 0 1 2 3 1 2
SYN003 -2.42 6.6 1689 35 0.9 0 2 3 1 3 1
SYN004 -2.14 7.7 1682 34 1.6 0 3 2 1 2 1
SYN005 -2.28 7.6 1764 34 1.8 0 3 3 1 0 1
SYN006 -2.48 5.4 2029 22 2.8 0 1 2 3 0 2
SYN007 -2.17 5.6 1805 21 1.9 1 2 3 2 1 2
SYN008 -1.56 5.4 1657 24 2.2 0 3 2 1 0 1
SYN009 -2.36 3.9 1781 33 0.4 0 3 2 2 1 2
SYN010 -2.38 7.1 1790 22 1.5 0 3 1 2 1 2
SYN011 -2.10 7.1 2008 32 1.2 1 3 1 1 0 2
SYN012 -1.78 5.0 2054 27 0.9 0 3 3 2 0 2
SYN013 -2.28 7.0 1855 32 0.9 0 2 2 2 0 2
SYN014 -1.59 7.4 2088 37 0.4 1 2 2 2 1 2
SYN015 -2.12 6.4 2050 26 1.1 0 2 1 3 2 2
SYN016 -1.54 4.0 1775 40 0.8 1 3 3 1 3 2
SYN017 -1.84 3.0 2113 37 0.6 1 3 3 1 3 1
SYN018 -2.24 7.3 2026 34 1.7 1 1 3 1 0 2
SYN019 -2.42 3.2 1659 33 0.9 1 1 1 2 3 1
SYN020 -2.24 4.6 1733 34 2.6 1 2 3 3 1 2
SYN021 -2.25 4.4 2186 32 0.6 1 3 3 2 1 1
SYN022 -1.97 8.0 2135 20 0.3 1 1 2 3 0 2
SYN023 -1.87 5.9 2023 28 0.5 0 2 1 1 2 1
SYN024 -1.94 4.5 2049 21 2.1 1 1 1 1 3 1
SYN025 -2.23 6.3 1672 37 2.8 0 3 2 3 0 1
;
run;

%macro RunReg(y,x);
PROC glm data=chemical_diet_starti_Caucasian;
  class momBMI_group momedu income_groupnew parity Cotinine_group;
model &y=&x momrace3*&x energy momage PA_Tot_v0 momrace3 momBMI_group momedu income_groupnew parity Cotinine_group;
run;
%mend;

%RunReg(log_BetaHCH,aMed_noalc);

proc datasets library=work nolist nodetails kill;
run; quit;

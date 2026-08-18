/* Adapted from "RRR.sas" (generate a diet-pattern score via reduced-rank
   regression against residualized chemical biomarkers). Original pulls from
   LIBNAME ep 'C:\nus_project\...\chemical_diet_final_analysis_res' (a
   private birth-cohort exposure dataset, already residualized upstream of
   this excerpt). Here that LIBNAME is replaced with 25 fabricated
   participants (sequential SYN### ids, no real values) carrying two
   residualized chemical biomarkers and five diet food-group scores. The
   PROC PLS call -- method=rrr, the details/censcale/varss options, the
   MODEL statement shape (multiple response variables on the left of =),
   and the OUTPUT xscore=/yscore= statement -- is byte-identical in
   structure to the original PBDE block (nfac=3); only the response and
   predictor variable counts are trimmed (9 responses down to 2, 20
   predictors down to 5) and nfac is reduced to 2 to match. The
   ods output xloadings=/xweights=/yweights= capture (and the downstream
   pbde_loading dataset built from it) is dropped: PROC PLS's DETAILS option
   is documented to emit those three ODS tables, but Jenner never creates
   them (confirmed engine bug, reported separately). The OUTPUT statement's
   xscore=/yscore= capture -- a separate code path -- works correctly and is
   kept as in the original. */

data chemical_diet_final_analysis_res;
  input subject_id $ log_BDE28_res log_BDE47_res
        DASH_ssbnj_s MED_nut_s DASH_lfdairy_s MED_meat_s AHEI_ssb_s;
  datalines;
SYN001 2.581 0.520 -0.92 1.48 1.34 -0.72 0.05
SYN002 -0.824 0.612 0.87 0.98 -0.73 0.13 0.56
SYN003 -0.423 -0.283 -0.33 -0.02 1.27 0.97 0.52
SYN004 -0.446 2.321 -0.81 -0.49 -1.03 0.27 0.89
SYN005 -0.559 -1.789 0.61 0.46 -0.75 1.38 1.47
SYN006 -0.371 -3.388 1.15 1.13 0.77 0.94 0.57
SYN007 1.325 1.370 -0.44 0.43 1.20 -0.02 -0.69
SYN008 -1.929 -0.671 1.02 1.48 1.22 0.91 -0.05
SYN009 0.954 2.119 -1.38 1.34 0.42 -0.79 -1.00
SYN010 -0.080 -0.379 -0.21 -1.18 -1.10 -0.75 0.46
SYN011 1.932 0.330 0.39 -0.72 0.64 -1.31 -0.74
SYN012 -1.962 -0.048 0.53 -1.38 1.38 -1.04 -0.95
SYN013 -0.337 -0.180 -0.27 -0.87 -0.15 -0.45 -0.24
SYN014 -0.613 0.965 0.47 -0.24 0.09 -0.61 -0.31
SYN015 0.977 0.520 0.01 -1.02 -0.55 0.17 -0.04
SYN016 -0.523 -0.564 0.96 -1.05 1.26 -0.48 -0.69
SYN017 -1.245 2.078 0.58 1.33 1.47 -0.11 0.91
SYN018 1.761 0.499 -0.73 -0.50 0.51 0.03 0.16
SYN019 -0.427 0.903 1.26 -1.42 -1.44 0.43 -1.25
SYN020 -0.032 0.796 -1.42 -0.33 1.42 1.08 -1.37
SYN021 2.152 -0.149 1.08 -0.97 -0.55 -1.02 0.71
SYN022 -0.161 -0.788 1.38 0.68 0.64 -0.23 1.07
SYN023 -1.655 -0.530 1.24 -1.29 -1.36 -0.79 1.27
SYN024 -0.463 0.856 0.17 0.14 -0.15 0.96 -0.11
SYN025 0.052 -0.538 0.75 -0.10 0.02 -1.10 1.11
;
run;

proc pls data=chemical_diet_final_analysis_res nfac=2 method=rrr
details censcale varss;
model log_BDE28_res log_BDE47_res=DASH_ssbnj_s MED_nut_s DASH_lfdairy_s MED_meat_s AHEI_ssb_s/solution;
output out=pattern xscore=scorex_lg_pbde yscore=scorey_lg_pbde;
run;

data rrr_pattern_goodgroup_pbde;
set Pattern;
run;

proc print data=rrr_pattern_goodgroup_pbde;
run;

proc datasets library=work nolist nodetails kill;
run; quit;

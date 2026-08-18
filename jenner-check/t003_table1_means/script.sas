/* Adapted from "Create restults for Table 1.sas" (compare the mean
   difference of chemicals between low and high dietary pattern score).
   Original pulls from LIBNAME ep 'C:\nus_project\...\chemical_diet_final_analysis'
   (a private birth-cohort exposure dataset). Here that LIBNAME is replaced
   with 20 fabricated participants (sequential SYN### ids, no real values)
   carrying two raw chemical biomarkers, TotalLipid, and the amed_median
   diet-quality group split. The lipid-adjustment formula
   (var_sqrt2/TotalLipid*100000), the PROC SORT + PROC MEANS
   MEAN MEDIAN STD QRANGE MAX MIN BY-group pattern, the VAR var--var range
   syntax, and the closing PROC NPAR1WAY WILCOXON are byte-identical in
   structure to the original; only the chemical panel is trimmed from ~90
   variables down to 2 representative ones (BetaHCH, HCB). */

data chemical_diet_final_analysis;
  input subject_id $ BetaHCH_sqrt2 HCB_sqrt2 TotalLipid amed_median;
  BetaHCH_adjusted=BetaHCH_sqrt2/TotalLipid*100000;
  HCB_adjusted=HCB_sqrt2/TotalLipid*100000;
  datalines;
SYN001 0.726 2.391 187.5 1
SYN002 2.348 2.151 336.8 1
SYN003 1.255 1.074 330.5 1
SYN004 2.914 1.758 285.1 1
SYN005 1.47 1.193 329.8 1
SYN006 1.572 1.475 307.7 1
SYN007 2.081 0.39 207.7 1
SYN008 2.264 1.555 359.5 1
SYN009 0.631 0.81 275.5 1
SYN010 2.367 0.729 341.2 1
SYN011 1.526 0.972 357.4 0
SYN012 0.768 2.354 227.6 0
SYN013 1.406 0.747 267.0 0
SYN014 2.606 0.786 288.5 0
SYN015 1.601 0.964 182.5 0
SYN016 2.245 1.213 267.4 0
SYN017 2.007 0.535 354.4 0
SYN018 2.727 0.859 354.0 0
SYN019 2.247 0.956 217.5 0
SYN020 0.71 1.211 262.8 0
;
run;

proc sort data=chemical_diet_final_analysis out=chemical_diet_final_analysis;
by amed_median;
run;

PROC MEANS MEAN MEDIAN STD QRANGE MAX MIN DATA=chemical_diet_final_analysis;
VAR BetaHCH_adjusted--HCB_adjusted;
by amed_median;
RUN;

proc npar1way wilcoxon data=chemical_diet_final_analysis;
Class amed_median;
var BetaHCH_adjusted HCB_adjusted;
run;

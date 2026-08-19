/* Adapted from "King County Housing Source Code.sas" (Weetynn/housingdata-dm-ii),
   lines 1436-1457: Hypothesis 5 -- "rare views command premium prices" --
   tested with PROC GLM ANOVA of log_price on the view classification.
   Sample rows below stand in for house_transformed. */

data house_transformed;
  infile datalines dsd dlm='|' missover;
  input price view;
  datalines;
475000|0
316000|0
802000|2
905000|0
700000|0
178500|0
950000|0
247000|0
387846|0
370000|0
529000|0
335000|0
465500|0
610000|0
389950|1
729000|0
298000|0
845000|3
421000|0
561500|0
399000|4
612000|3
288000|1
733500|2
;
run;

data house_transformed;
    set house_transformed;
    log_price = log(price);
run;

/* ANOVA for Price and View Rating */
proc glm data=house_transformed;
    class view; /* 'view' is treated as a categorical variable */
    model log_price = view; /* log-transformed price is the dependent variable and 'view' is the independent variable */
    title "ANOVA: Log-Transformed Price vs. View Rating";
run;
quit;

/* Adapted from Super_Bowl.sas (Rebecca-Calhoun/sas_graduate_projects) */
/* This is the author's residual-diagnostics chain, run verbatim: the
   PROC LOGISTIC OUTPUT statement (pred=/resdev=/reschi=), PROC UNIVARIATE
   with a HISTOGRAM statement, four PROC SGPLOT calls (two scatter+refline,
   two histogram+density), PROC MEANS, a flagging DATA step, and PROC FREQ --
   same variable names, same options (including the author's literal
   color=BIOY marker/fill color), run against a self-contained inline mock
   dataset. The author's model uses /firth on this block; this bundle uses the
   unpenalized fit (matching the technique in the file's earlier stepwise
   PROC LOGISTIC block) so the OUTPUT statement's diagnostics are populated. */

data NFL_merge;
    input Team $ Season def_fum_td off_3rd_md def_pass_td_allowed def_fum_recovered
        def_rush_40plus_allowed championship_win normalized_power_rank preseaon_power_rank;
    datalines;
Chiefs 2022 189 79 309 373 295 0 0.066667 15
Chiefs 2023 82 197 369 29 369 0 0.111111 9
Chiefs 2024 98 34 276 50 216 1 0.032258 31
Eagles 2022 67 34 317 270 67 0 0.142857 7
Eagles 2023 113 189 183 35 90 0 0.125 8
Eagles 2024 337 259 98 115 146 1 0.076923 13
49ers 2022 199 380 398 199 70 0 0.03125 32
49ers 2023 13 9 20 52 111 0 0.043478 23
49ers 2024 354 384 93 169 123 1 0.083333 12
Ravens 2022 106 244 77 209 397 0 0.066667 15
Ravens 2023 281 13 137 277 251 0 0.071429 14
Ravens 2024 242 306 259 51 170 0 0.2 5
Bills 2022 153 14 271 292 118 0 0.25 4
Bills 2023 55 187 382 237 187 0 0.142857 7
Bills 2024 26 339 64 303 141 0 0.5 2
Cowboys 2022 216 110 373 246 221 0 0.035714 28
Cowboys 2023 28 159 80 254 386 0 0.038462 26
Cowboys 2024 325 39 179 302 388 0 0.166667 6
;
run;

data conferences;
    length Team $10 Conference_Type $3;
    input Team $ Conference_Type $;
    datalines;
Chiefs AFC
Eagles NFC
49ers NFC
Ravens AFC
Bills AFC
Cowboys NFC
;
run;

proc sort data=NFL_merge; by Team; run;
proc sort data=conferences; by Team; run;

data NFL_merge;
    merge NFL_merge(in=a) conferences(in=b);
    by Team;
    if a;
run;

proc sort data=NFL_merge; by Team Season; run;

/*lag the merged dataset (author's array-lag logic, trimmed to the Firth model's predictors)*/
data NFL_lag;
    set NFL_merge;
    by Team Season;

    array orig_vars {*}
        def_fum_td off_3rd_md def_pass_td_allowed def_fum_recovered def_rush_40plus_allowed;

    array lag_vars {*}
        lag_def_fum_td lag_off_3rd_md lag_def_pass_td_allowed lag_def_fum_recovered lag_def_rush_40plus_allowed;

    array temp_vars {5} _temporary_;

    do i = 1 to dim(orig_vars);
        temp_vars{i} = lag(orig_vars{i});
        if first.Team then lag_vars{i} = .;
        else lag_vars{i} = temp_vars{i};
    end;

    drop i;
run;

proc logistic data=NFL_lag descending;
    class Team Conference_Type / param=ref;
    model championship_win(event='1') =
        normalized_power_rank
        lag_def_fum_td
        lag_off_3rd_md
        lag_def_pass_td_allowed
        lag_def_fum_recovered
        lag_def_rush_40plus_allowed;

    output out=residuals_data
        pred=pred_prob
        resdev=dev_residual
        reschi=pearson_residual;
run;

proc print data=residuals_data;
    var Team Season championship_win pred_prob dev_residual pearson_residual;
    title "Residual Analysis from Firth Logistic Model";
run;

proc univariate data=residuals_data;
    var dev_residual pearson_residual;
    histogram;
    title "Distribution of Residuals";
run;

proc sgplot data=residuals_data;
    scatter x=pred_prob y=dev_residual / markerattrs=(symbol=circlefilled color=BIOY);
    refline 0 / axis=y lineattrs=(color=red pattern=shortdash);
    title "Deviance Residuals vs. Predicted Probability";
    xaxis label="Predicted Probability";
    yaxis label="Deviance Residual";
run;

proc sgplot data=residuals_data;
    scatter x=pred_prob y=pearson_residual / markerattrs=(symbol=circlefilled color=BIOY);
    refline 0 / axis=y lineattrs=(color=red pattern=shortdash);
    title "Pearson Residuals vs. Predicted Probability";
    xaxis label="Predicted Probability";
    yaxis label="Pearson Residual";
run;

proc sgplot data=residuals_data;
    histogram dev_residual / fillattrs=(color=BIOY) transparency=0.2;
    density dev_residual / type=normal lineattrs=(color=black);
    title "Histogram of Deviance Residuals";
run;

proc sgplot data=residuals_data;
    histogram pearson_residual / fillattrs=(color=BIOY) transparency=0.2;
    density pearson_residual / type=normal lineattrs=(color=black);
    title "Histogram of Pearson Residuals";
run;

proc means data=residuals_data min max mean stddev;
    var dev_residual pearson_residual;
run;

data flagged_residuals;
    set residuals_data;
    flag_dev = (abs(dev_residual) > 2);
    flag_pearson = (abs(pearson_residual) > 2);
run;

proc freq data=flagged_residuals;
    tables flag_dev flag_pearson;
run;

proc print data=flagged_residuals;
    where flag_dev = 1 or flag_pearson = 1;
    var Team Season championship_win pred_prob dev_residual pearson_residual;
    title "Observations with High Deviance or Pearson Residuals";
run;

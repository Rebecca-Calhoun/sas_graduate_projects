/* Adapted from Super_Bowl.sas (Rebecca-Calhoun/sas_graduate_projects) */
/* Self-contained version of the author's array-lag DATA step + stepwise
   PROC LOGISTIC, built entirely from inline DATALINES (no external file --
   this is the bundle referenced directly by /v1/quick in the PR body,
   since /v1/quick posts only the script text with no --input upload). */

data NFL_merge;
    length Team $10;
    input Team $ Season off_pass_td off_int def_sacks def_int_made championship_win normalized_power_rank;
    datalines;
Chiefs 2022 27 10 45 12 0 0.15625
Chiefs 2023 31 9 41 14 0 0.09375
Chiefs 2024 33 8 48 15 1 0.03125
Eagles 2022 29 11 38 10 0 0.21875
Eagles 2023 26 12 35 9 0 0.28125
Eagles 2024 35 7 44 16 1 0.06250
49ers 2022 30 9 42 13 0 0.18750
49ers 2023 28 8 40 11 0 0.15625
49ers 2024 32 6 39 12 1 0.09375
Ravens 2022 22 13 36 8 0 0.31250
Ravens 2023 24 10 33 9 0 0.34375
Ravens 2024 27 9 37 10 0 0.25000
;
run;

proc sort data=NFL_merge;
    by Team Season;
run;

/*lag the merged dataset*/
data NFL_lag;
    set NFL_merge;
    by Team Season;

    array orig_vars {*}
        off_pass_td off_int def_sacks def_int_made;

    array lag_vars {*}
        lag_off_pass_td lag_off_int lag_def_sacks lag_def_int_made;

    array temp_vars {4} _temporary_;

    do i = 1 to dim(orig_vars);
        temp_vars{i} = lag(orig_vars{i});
        if first.Team then lag_vars{i} = .;
        else lag_vars{i} = temp_vars{i};
    end;

    drop i;
run;

proc print data=NFL_lag;
run;

/*run logistic regression with lagged dataset and pre-season power rankings*/
proc logistic data=NFL_lag descending;
model championship_win(event='1') =
    lag_off_pass_td lag_off_int lag_def_sacks lag_def_int_made
    normalized_power_rank
    / selection=stepwise slentry=0.3 slstay=0.3;
run;

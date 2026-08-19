/* Adapted from Super_Bowl.sas (Rebecca-Calhoun/sas_graduate_projects) */
/* This is the author's final Firth-corrected PROC LOGISTIC + SCORE block,
   exactly as written (same predictor list, /firth option, priorevent=0.0625
   comment and all), run against a small self-contained inline dataset instead
   of the real NFL_new.csv / Conferences.xlsx pair, and predicting the 2024
   in-sample season instead of an out-of-sample 2025 (the mock data only
   covers 2022-2024). */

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
    length Team $10 Conference $10 Conference_Type $3 Conference_Region $5;
    input Team $ Conference $ Conference_Type $ Conference_Region $;
    datalines;
Chiefs AFC_West AFC West
Eagles NFC_East NFC East
49ers NFC_West NFC West
Ravens AFC_North AFC North
Bills AFC_East AFC East
Cowboys NFC_East NFC East
;
run;

proc sort data=NFL_merge; by Team; run;
proc sort data=conferences; by Team; run;

data NFL_merge;
    merge NFL_merge(in=a) conferences(in=b);
    by Team;
    if a;
run;

proc sort data=NFL_merge;
    by Team Season;
run;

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

data NFL_2024;
    set NFL_lag;
    if Season = 2024;
run;

/*use firth to fix convergence*/
/*lowest AIC Firth with entry/stay 0.3*/
proc logistic data=NFL_lag descending;
    class Team Conference_Type / param=ref;
model championship_win(event='1')=
normalized_power_rank
lag_def_fum_td
lag_off_3rd_md
lag_def_pass_td_allowed
lag_def_fum_recovered
lag_def_rush_40plus_allowed
/firth;
    score data=NFL_2024
          out=pred_2024
          priorevent=0.0625; /* 2 winners from 32 teams — 2/32 = 0.0625 */
run;

proc sort data=pred_2024;
    by descending P_1;
run;

proc print data=pred_2024;
    var Team Season championship_win P_1 Conference Conference_Type Conference_Region preseaon_power_rank; /* P_1 is the predicted prob of win=1 */
run;

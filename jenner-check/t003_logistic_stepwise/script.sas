/* Adapted from Super_Bowl.sas (Rebecca-Calhoun/sas_graduate_projects) */
/* Original model statement lists 91 lag_* predictors + normalized_power_rank
   against 224 real team-seasons. This bundle keeps the author's exact
   PROC LOGISTIC shape -- descending, class Team Conference_Type / param=ref,
   selection=stepwise slentry=0.3 slstay=0.3 -- but trims the predictor list to
   a subset of the same lag_* variables so stepwise selection has a workable
   predictor-to-observation ratio against the 18-row mock sample. Self-contained
   inline DATALINES stand in for the original PROC IMPORT of NFL_new.csv. */

data NFL_merge;
    input Team $ Season off_pass_att off_pass_cmp off_cmp_pct off_yds_per_att off_pass_td
        off_int off_qb_rating def_pass_td_allowed def_sacks st_fg_pct
        championship_win normalized_power_rank;
    datalines;
Chiefs 2022 327 57 10.0 140 114 71 294.6 309 343 151.8 0 0.066667
Chiefs 2023 16 161 160.5 33 290 367 125.9 369 271 34.3 0 0.111111
Chiefs 2024 337 243 378.7 84 270 310 169.3 276 229 334.4 1 0.032258
Eagles 2022 109 205 361.0 84 1 199 106.1 317 125 119.8 0 0.142857
Eagles 2023 380 283 62.2 144 107 367 137.2 183 179 256.6 0 0.125
Eagles 2024 133 91 232.2 135 55 305 173.8 98 263 18.5 1 0.076923
49ers 2022 367 356 153.6 204 75 335 275.0 398 356 293.9 0 0.03125
49ers 2023 14 199 134.5 347 370 84 336.2 20 346 340.1 0 0.043478
49ers 2024 272 219 264.6 35 331 174 5.1 93 339 108.4 1 0.083333
Ravens 2022 98 110 295.4 141 301 389 209.9 77 135 188.0 0 0.066667
Ravens 2023 135 320 235.9 101 58 278 89.9 137 45 75.0 0 0.071429
Ravens 2024 136 281 52.4 147 357 248 48.6 259 197 364.2 0 0.2
Bills 2022 240 400 387.7 173 354 203 259.9 271 353 397.1 0 0.25
Bills 2023 310 381 198.7 146 117 310 320.8 382 241 163.3 0 0.142857
Bills 2024 120 275 54.3 232 343 380 278.6 64 215 88.6 0 0.5
Cowboys 2022 31 245 338.9 218 55 251 285.0 373 147 338.1 0 0.035714
Cowboys 2023 287 392 327.4 314 329 285 10.5 80 154 51.7 0 0.038462
Cowboys 2024 379 21 174.5 235 160 294 171.7 179 321 29.7 0 0.166667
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

proc sort data=NFL_merge;
    by Team Season;
run;

/*lag the merged dataset (author's array-lag logic, trimmed predictor list)*/
data NFL_lag;
    set NFL_merge;
    by Team Season;

    array orig_vars {*}
        off_pass_att off_pass_cmp off_cmp_pct off_yds_per_att off_pass_td
        off_int off_qb_rating def_pass_td_allowed def_sacks st_fg_pct;

    array lag_vars {*}
        lag_off_pass_att lag_off_pass_cmp lag_off_cmp_pct lag_off_yds_per_att lag_off_pass_td
        lag_off_int lag_off_qb_rating lag_def_pass_td_allowed lag_def_sacks lag_st_fg_pct;

    array temp_vars {10} _temporary_;

    do i = 1 to dim(orig_vars);
        temp_vars{i} = lag(orig_vars{i});
        if first.Team then lag_vars{i} = .;
        else lag_vars{i} = temp_vars{i};
    end;

    drop i;
run;

/*run logistic regression with lagged dataset and pre-season power rankings*/
proc logistic data=NFL_lag descending;
    class Team Conference_Type / param=ref;

model championship_win(event='1') =
        lag_off_pass_att lag_off_pass_cmp lag_off_cmp_pct lag_off_qb_rating
        lag_def_pass_td_allowed lag_def_sacks lag_st_fg_pct
        normalized_power_rank
        / selection=stepwise slentry=0.3 slstay=0.3;
run;

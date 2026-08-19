/* Adapted from Super_Bowl.sas (Rebecca-Calhoun/sas_graduate_projects) */
/* This is the author's lagged-feature DATA step, byte-for-byte, run against a
   self-contained inline mock dataset (18 rows = 6 teams x 3 seasons, all 91
   columns the lag arrays reference) so the BY Team Season / first.Team lag
   logic below has real multi-season history to lag across. */

data NFL_merge;
    input Team $ Season off_pass_att off_pass_cmp off_cmp_pct off_yds_per_att off_pass_yds off_pass_td
        off_int off_qb_rating off_first_downs off_first_down_pct off_pass_20plus off_pass_40plus off_sacks_taken off_sack_yds_lost
        off_rush_att off_rush_yds off_rush_avg off_rush_td off_rush_20plus off_rush_40plus off_rush_1st off_rush_1st_pct
        off_rush_fum off_rec off_rec_yds off_yds_per_rec off_rec_td off_rec_20plus off_rec_40plus off_rec_1st
        off_rec_1st_pct off_rec_fum off_total_td off_2pt_conv off_3rd_att off_3rd_md off_4th_att off_4th_md
        off_scrim_plays def_pass_att def_pass_cmp def_pass_cmp_pct def_pass_yds_per_att def_pass_yds def_pass_td_allowed def_pass_int_made
        def_opp_qb_rating def_pass_1st def_pass_1st_pct def_pass_20plus_allowed def_pass_40plus_allowed def_rush_att def_rush_yds def_rush_avg
        def_rush_td_allowed def_rush_20plus_allowed def_rush_40plus_allowed def_rush_1st def_rush_1st_pct def_rush_fum_recovered def_rec_allowed def_rec_yds_allowed
        def_yds_per_rec_allowed def_rec_td_allowed def_rec_20plus_allowed def_rec_40plus_allowed def_rec_1st def_rec_1st_pct def_rec_fum_recovered def_passes_defended
        def_fum_td def_safety def_int_td def_sacks def_comb_tackles def_assist_tackles def_solo_tackles def_3rd_att
        def_3rd_md def_4th_att def_4th_md def_scrim_plays def_forced_fumbles def_fum_recovered def_int_yds st_fg_made
        st_fg_pct st_xp_made st_xp_pct st_kick_return_td st_punt_return_td;
    datalines;
Chiefs 2022 327 57 10.0 140 125 114 71 294.6 346 296.3 279 44 216 16 15 47 87.5 258 308 13 101 286.4 359 279 214 112 229 301 142 388 322.3 357 216 174 142 79 110 390 172 52 47 152.0 183 176 309 135 322.9 373 183.8 63 193 282 150 331.8 316 185 295 360 27.8 338 116 395 148 40 119 51 142 181.4 186 83 189 181 107 343 136 359 349 331 36 311 325 87 273 373 125 236 151.8 327 275.3 112 350
Chiefs 2023 16 161 160.5 33 108 290 367 125.9 335 199.7 329 234 135 71 126 381 224.5 134 382 299 298 159.8 112 70 260 252 46 386 24 78 251.0 348 216 305 32 197 195 305 239 270 128 388.4 5 348 369 58 272.7 274 300.4 393 328 57 150 173.9 232 1 369 134 388.8 390 91 259 54 320 152 327 311 79.6 191 390 82 276 398 271 0 306 165 250 9 57 185 157 122 29 123 40 34.3 248 326.4 389 272
Chiefs 2024 337 243 378.7 84 135 270 310 169.3 108 371.6 386 373 102 365 159 204 398.1 332 191 224 231 48.4 115 32 173 10 301 283 117 112 2.9 362 323 30 117 34 16 169 36 263 121 111.4 248 109 276 67 289.3 292 230.5 124 242 97 48 38.8 220 181 216 239 345.5 27 344 334 330 50 31 206 173 320.2 55 127 98 97 274 229 71 216 93 142 236 127 38 226 281 50 25 276 334.4 47 370.5 121 85
Eagles 2022 109 205 361.0 84 194 1 199 106.1 232 114.1 356 374 338 367 249 79 76.0 111 29 296 277 24.4 160 29 25 299 244 257 271 29 384.3 41 95 35 304 34 345 120 206 61 291 98.5 304 20 317 41 167.7 298 226.1 161 133 342 366 125.7 135 202 67 330 120.0 161 384 37 4 234 318 288 37 215.1 259 135 67 178 35 125 189 145 80 224 278 360 154 313 334 270 4 283 119.8 339 41.4 68 135
Eagles 2023 380 283 62.2 144 309 107 367 137.2 351 253.7 135 258 128 26 47 324 169.4 141 22 1 394 52.3 134 82 379 226 282 361 218 4 44.7 353 76 279 18 189 298 282 75 220 65 16.7 186 20 183 107 272.8 341 41.1 399 286 317 383 61.8 121 83 90 12 71.7 170 400 210 342 376 127 136 359 43.2 19 240 113 102 235 179 156 116 114 12 337 98 204 168 142 35 395 179 256.6 204 271.8 274 169
Eagles 2024 133 91 232.2 135 19 55 305 173.8 373 314.6 223 310 59 197 295 97 101.9 362 223 0 275 274.7 379 377 343 100 186 220 35 169 249.3 339 63 368 153 259 158 341 209 167 206 278.9 283 65 98 215 266.0 194 270.9 89 315 154 207 219.2 0 155 146 220 314.3 310 335 164 238 226 226 345 261 189.3 376 86 337 43 145 263 339 324 317 171 47 384 120 344 158 115 101 12 18.5 243 244.5 393 37
49ers 2022 367 356 153.6 204 124 75 335 275.0 384 344.2 54 398 112 90 356 265 185.8 285 127 62 68 320.6 341 271 286 304 162 386 226 368 356.8 218 280 228 81 380 243 230 132 384 126 335.9 141 392 398 266 193.8 122 109.8 39 365 120 139 134.3 276 41 70 118 153.2 78 361 109 32 212 208 169 238 166.3 105 215 199 394 299 356 10 391 294 194 244 3 180 152 385 199 214 382 293.9 308 359.1 249 112
49ers 2023 14 199 134.5 347 207 370 84 336.2 65 392.3 273 13 303 288 339 13 33.6 219 69 236 25 104.1 167 108 232 167 172 389 194 385 380.5 215 129 41 240 9 383 276 26 179 114 260.1 399 333 20 386 12.4 126 79.7 10 318 122 64 189.4 58 288 111 358 102.5 188 85 310 310 382 367 58 83 385.9 55 296 13 159 294 346 192 203 366 101 38 303 353 321 124 52 356 154 340.1 307 322.2 289 400
49ers 2024 272 219 264.6 35 259 331 174 5.1 215 328.9 54 221 325 235 362 78 174.2 375 267 333 315 323.3 275 396 247 238 223 374 303 165 340.7 44 142 230 124 384 237 291 312 342 194 134.6 253 166 93 249 84.8 132 136.1 305 359 284 5 206.7 97 43 123 208 195.4 388 123 353 243 330 364 251 8 37.2 113 207 354 124 156 339 297 188 242 283 271 176 217 381 281 169 180 232 108.4 128 92.2 369 98
Ravens 2022 98 110 295.4 141 370 301 389 209.9 144 392.2 99 151 184 91 154 7 283.2 64 140 23 283 116.9 64 326 385 251 52 6 293 240 191.5 174 94 26 129 244 58 33 205 251 37 230.8 351 27 77 76 324.5 155 34.1 127 60 391 213 242.5 316 115 397 194 180.2 226 152 301 219 156 291 317 312 384.0 50 390 106 320 108 135 338 41 80 122 88 282 38 80 1 209 230 304 188.0 16 92.6 361 144
Ravens 2023 135 320 235.9 101 217 58 278 89.9 76 363.4 72 36 84 157 304 383 329.7 147 224 63 352 121.6 206 139 256 276 252 224 41 20 355.8 376 165 309 128 13 46 117 345 294 300 380.3 391 344 137 295 16.1 387 70.1 265 333 142 92 398.8 223 325 251 240 139.2 170 164 343 53 82 168 210 253 115.3 205 389 281 18 232 45 161 129 165 59 395 206 263 0 336 277 236 27 75.0 185 249.1 255 320
Ravens 2024 136 281 52.4 147 224 357 248 48.6 322 243.5 122 363 159 282 7 282 163.2 115 58 236 331 332.9 255 366 149 260 361 139 212 241 97.5 282 74 196 97 306 260 382 69 35 141 309.1 212 174 259 136 328.2 144 290.4 300 296 250 76 178.6 247 176 170 390 217.4 233 164 96 357 122 292 196 397 164.3 162 381 242 361 195 197 339 333 77 253 18 64 257 302 169 51 225 269 364.2 7 289.0 209 335
Bills 2022 240 400 387.7 173 319 354 203 259.9 168 340.9 273 194 320 367 388 249 349.0 18 316 35 323 273.8 147 116 382 46 222 50 389 360 349.0 227 85 355 153 14 23 166 28 150 183 149.9 74 125 271 210 226.4 92 68.0 40 312 317 349 96.3 298 73 118 326 101.6 130 341 4 238 147 346 279 37 176.7 176 300 153 327 217 353 128 233 154 101 196 247 54 121 195 292 183 151 397.1 151 8.8 337 202
Bills 2023 310 381 198.7 146 397 117 310 320.8 112 254.6 317 128 386 369 392 337 272.3 70 321 49 330 15.8 225 17 296 186 374 67 46 167 299.0 89 102 67 276 187 271 256 139 84 131 365.6 246 151 382 173 321.7 239 385.2 72 386 346 370 269.8 203 285 187 202 5.6 274 63 232 188 344 383 344 299 152.4 326 190 55 345 119 241 12 317 287 167 312 113 331 32 325 237 358 332 163.3 71 18.1 19 155
Bills 2024 120 275 54.3 232 189 343 380 278.6 276 167.7 380 372 212 335 50 250 246.3 143 16 353 111 177.4 120 185 50 351 188 278 330 31 159.3 97 62 232 46 339 108 328 327 305 10 20.2 170 124 64 289 82.1 391 221.7 300 110 168 396 59.0 305 1 141 66 216.1 89 56 338 13 67 7 183 301 129.5 89 135 26 64 379 215 269 58 381 32 243 229 398 185 262 303 55 257 88.6 314 17.3 337 266
Cowboys 2022 31 245 338.9 218 351 55 251 285.0 227 29.4 41 164 75 33 64 140 249.7 299 280 364 195 397.9 271 150 232 258 309 220 50 58 341.1 333 393 282 369 110 220 231 116 211 173 331.0 204 212 373 48 125.0 160 266.0 191 78 242 34 36.5 43 47 221 381 295.5 66 284 30 300 287 287 168 62 164.3 340 384 216 369 26 147 307 159 180 53 295 259 108 79 336 246 114 179 338.1 188 46.0 142 293
Cowboys 2023 287 392 327.4 314 345 329 285 10.5 336 331.8 136 14 139 359 390 158 368.6 179 3 92 289 262.9 35 72 379 324 15 46 382 110 150.5 232 174 80 189 159 369 166 397 290 305 34.0 26 79 80 386 247.1 345 32.6 226 338 248 310 176.8 139 110 386 58 138.1 56 145 347 347 303 249 269 157 18.2 202 306 28 3 104 154 108 392 70 391 130 148 167 61 3 254 382 89 51.7 272 281.5 256 286
Cowboys 2024 379 21 174.5 235 39 160 294 171.7 207 283.8 213 148 207 10 166 87 320.5 316 235 353 45 174.7 54 124 223 301 205 268 40 158 298.3 113 170 398 86 39 261 324 58 271 261 77.6 397 178 179 372 383.3 330 326.0 120 52 131 101 69.4 78 389 388 38 70.9 395 321 252 237 386 288 389 229 272.5 289 329 325 319 165 321 161 77 225 34 240 226 323 155 140 302 28 259 29.7 236 180.8 29 188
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
        off_pass_att off_pass_cmp off_cmp_pct off_yds_per_att off_pass_yds off_pass_td
        off_int off_qb_rating off_first_downs off_first_down_pct off_pass_20plus
        off_pass_40plus off_sacks_taken off_sack_yds_lost off_rush_att off_rush_yds
        off_rush_avg off_rush_td off_rush_20plus off_rush_40plus off_rush_1st
        off_rush_1st_pct off_rush_fum off_rec off_rec_yds off_yds_per_rec
        off_rec_td off_rec_20plus off_rec_40plus off_rec_1st off_rec_1st_pct
        off_rec_fum off_total_td off_2pt_conv off_3rd_att off_3rd_md off_4th_att
        off_4th_md off_scrim_plays def_pass_att def_pass_cmp def_pass_cmp_pct
        def_pass_yds_per_att def_pass_yds def_pass_td_allowed def_pass_int_made
        def_opp_qb_rating def_pass_1st def_pass_1st_pct def_pass_20plus_allowed
        def_pass_40plus_allowed def_rush_att def_rush_yds def_rush_avg
        def_rush_td_allowed def_rush_20plus_allowed def_rush_40plus_allowed
        def_rush_1st def_rush_1st_pct def_rush_fum_recovered def_rec_allowed
        def_rec_yds_allowed def_yds_per_rec_allowed def_rec_td_allowed
        def_rec_20plus_allowed def_rec_40plus_allowed def_rec_1st def_rec_1st_pct
        def_rec_fum_recovered def_passes_defended def_fum_td def_safety def_int_td
        def_sacks def_comb_tackles def_assist_tackles def_solo_tackles def_3rd_att
        def_3rd_md def_4th_att def_4th_md def_scrim_plays def_forced_fumbles
        def_fum_recovered def_int_yds st_fg_made st_fg_pct st_xp_made
        st_xp_pct st_kick_return_td st_punt_return_td;

    /* lag variable array */
    array lag_vars {*}
        lag_off_pass_att lag_off_pass_cmp lag_off_cmp_pct lag_off_yds_per_att lag_off_pass_yds lag_off_pass_td
        lag_off_int lag_off_qb_rating lag_off_first_downs lag_off_first_down_pct lag_off_pass_20plus
        lag_off_pass_40plus lag_off_sacks_taken lag_off_sack_yds_lost lag_off_rush_att lag_off_rush_yds
        lag_off_rush_avg lag_off_rush_td lag_off_rush_20plus lag_off_rush_40plus lag_off_rush_1st
        lag_off_rush_1st_pct lag_off_rush_fum lag_off_rec lag_off_rec_yds lag_off_yds_per_rec
        lag_off_rec_td lag_off_rec_20plus lag_off_rec_40plus lag_off_rec_1st lag_off_rec_1st_pct
        lag_off_rec_fum lag_off_total_td lag_off_2pt_conv lag_off_3rd_att lag_off_3rd_md lag_off_4th_att
        lag_off_4th_md lag_off_scrim_plays lag_def_pass_att lag_def_pass_cmp lag_def_pass_cmp_pct
        lag_def_pass_yds_per_att lag_def_pass_yds lag_def_pass_td_allowed lag_def_pass_int_made
        lag_def_opp_qb_rating lag_def_pass_1st lag_def_pass_1st_pct lag_def_pass_20plus_allowed
        lag_def_pass_40plus_allowed lag_def_rush_att lag_def_rush_yds lag_def_rush_avg
        lag_def_rush_td_allowed lag_def_rush_20plus_allowed lag_def_rush_40plus_allowed
        lag_def_rush_1st lag_def_rush_1st_pct lag_def_rush_fum_recovered lag_def_rec_allowed
        lag_def_rec_yds_allowed lag_def_yds_per_rec_allowed lag_def_rec_td_allowed
        lag_def_rec_20plus_allowed lag_def_rec_40plus_allowed lag_def_rec_1st lag_def_rec_1st_pct
        lag_def_rec_fum_recovered lag_def_passes_defended lag_def_fum_td lag_def_safety lag_def_int_td
        lag_def_sacks lag_def_comb_tackles lag_def_assist_tackles lag_def_solo_tackles lag_def_3rd_att
        lag_def_3rd_md lag_def_4th_att lag_def_4th_md lag_def_scrim_plays lag_def_forced_fumbles
        lag_def_fum_recovered lag_def_int_yds lag_st_fg_made lag_st_fg_pct lag_st_xp_made
        lag_st_xp_pct lag_st_kick_return_td lag_st_punt_return_td;

    /* temp array to store lag values */
    array temp_vars {102} _temporary_;

    /* Always call lag, but only assign when not first of team */
    do i = 1 to dim(orig_vars);
        temp_vars{i} = lag(orig_vars{i});
        if first.Team then lag_vars{i} = .;
        else lag_vars{i} = temp_vars{i};
    end;

    drop i;
run;

proc print data=NFL_lag;
run;
proc contents data=NFL_lag;
run;

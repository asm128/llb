@REM Array of repositories
set "repos=llt llc_samples llc_games llc_data llc_samples_data llc_games_data"
set "brnch=llb_baseline"

@REM Loop through each repository
@for %%i in (%repos%) do (
    cd %%i
    git checkout %brnch%
    git pull
    cd ..
    git add %%i
)

@echo git commit -m "Updated submodules to latest heads."
@echo git push

@REM # Array of repositories
@REM repos=("llc" "llt" "llc_samples" "llc_games" "llc_data" "llc_samples_data" "llc_games_data")
@REM brnch=llb_baseline

@REM # Loop through each repository
@REM for repo in "${repos[@]}"
@REM do
@REM     cd "$repo"
@REM     git checkout $brnch
@REM     git pull
@REM     cd ..
@REM     git add "$repo"
@REM done

@REM # echo git commit -m "Updated submodules to latest heads."
@REM # echo git push
